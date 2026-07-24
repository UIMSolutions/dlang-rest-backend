module app;

import vibe.http.server;
import vibe.http.router;
import vibe.web.rest;
import vibe.core.core : runApplication;
import std.process : environment;
import std.conv : to;

import api;
@safe:
// Implementierung des API-Interfaces
class MyApiImpl : IMyApi {
    override string getStatus() {
        return "REST-Service läuft erfolgreich auf der SAP BTP!";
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
    // vibe.d registriert alle Interface-Methoden automatisch als HTTP-Routen
    router.registerRestInterface(new MyApiImpl());

    listenHTTP(settings, router);
    runApplication();
}

