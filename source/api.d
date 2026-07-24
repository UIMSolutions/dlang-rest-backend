module api;

import vibe.web.rest;

struct UserData {
    string name;
    string email;
    int id;
}

interface IMyApi {
    // Generiert automatisch eine GET-Route unter /api/status
    @path("/api/status") string getStatus();

    // Generiert eine POST-Route unter /api/user
    @path("/api/user") UserData createUser(string name, string email);
}
