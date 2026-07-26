module app;

import vibe.http.server;
import vibe.http.router;
import vibe.web.rest;
import vibe.core.core : runApplication;
import std.process : environment;
import std.conv : to;

import api;
import auth_middleware;
@safe:
// Implementierung des API-Interfaces
class MyApiImpl : IMyApi {
    override string getStatus() {
        return "REST-Service running on SAP BTP!";
    }

    override UserData createUser(string name, string email) {
        // Simulierter Create-Prozess
        return UserData(name, email, 42);
    }
}

void main()
{
    auto settings = new HTTPServerSettings;
    ushort port = environment.get("PORT", "8080").to!ushort;
    settings.port = port;
    settings.bindAddresses = ["0.0.0.0"];

    auto router = new URLRouter;
    router.get("/healthz", (req, res) => res.writeBody("OK"));
    router.registerRestInterface(new MyApiImpl());


    // Geschützter Bereich: Middleware vorschalten
    auto protectedApi = new URLRouter;
    protectedApi.any("*", &validateXsuaaToken); // Greift für alle geschützten Routen
    protectedApi.get("/data", &handleGetData);
    router.get("/api/*", protectedApi); // Alle API-Routen im geschützten Bereich

    // vibe.d registriert alle Interface-Methoden automatisch als HTTP-Routen

    listenHTTP(settings, router);
    runApplication();
}

void handleGetData(HTTPServerRequest req, HTTPServerResponse res)
{
    string userId = req.params.get("user_id", "Unknown");
    res.writeJsonBody(["message": "Hallo " ~ userId ~ ", hier sind deine SAP-Daten!"]);
}