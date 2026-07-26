module auth_middleware;

import vibe.d;
import std.string : startsWith;
import std.base64 : Base64URL;
import std.json;

// Middleware-Funktion
void validateXsuaaToken(HTTPServerRequest req, HTTPServerResponse res)
{
    // 1. Authorization-Header auslesen
    auto authHeader = req.headers.get("Authorization", "");
    
    if (!authHeader.startsWith("Bearer ")) {
        res.writeJsonBody(["error": "Unauthenticated: Missing Bearer Token"], HTTPStatus.unauthorized);
        return; // bricht die Bearbeitung ab
    }

    string jwtToken = authHeader[7 .. $]; // "Bearer " abschneiden

    try {
        // 2. Token parsen & validieren
        JSONValue payload = parseAndVerifyJwt(jwtToken);

        // 3. Optional: Scopes / Rollen prüfen
        if (!hasRequiredScope(payload, "DisplayPermission")) {
            res.writeJsonBody(["error": "Forbidden: Insufficient Scopes"], HTTPStatus.forbidden);
            return;
        }

        // 4. Relevanten Context an den Request hängen (z.B. User-ID oder Tenant-ID)
        req.params["user_id"] = payload["user_name"].str;
        req.params["tenant_id"] = payload["zid"].str; // Subaccount/Tenant ID in XSUAA

    } catch (Exception e) {
        res.writeJsonBody(["error": "Invalid Token: " ~ e.msg], HTTPStatus.unauthorized);
        return;
    }
}

// Hilfsfunktion: JWT Payload dekodieren (vereinfachtes Schema)
private JSONValue parseAndVerifyJwt(string token)
{
    import std.array : split;
    auto parts = token.split(".");
    if (parts.length != 3) throw new Exception("Malformed JWT");

    // Hinweis: Hier musst du zusätzlich die RSA256 Signatur 
    // mit dem Public Key aus VCAP_SERVICES verifizieren!

    // Payload (Teil 2) Base64URL-dekodieren
    auto decodedPayload = cast(string) Base64URL.decode(padBase64(parts[1]));
    return parseJSON(decodedPayload);
}

private string padBase64(string input) {
    auto b64 = input;
    while (b64.length % 4 != 0) b64 ~= "=";
    return b64;
}

private bool hasRequiredScope(JSONValue payload, string requiredScope) {
    if ("scope" in payload && payload["scope"].type == JSONType.array) {
        foreach (s; payload["scope"].array) {
            // XSUAA Scopes haben oft das Format: <xsappname>.<scopename>
            if (s.str.endsWith("." ~ requiredScope)) return true;
        }
    }
    return false;
}