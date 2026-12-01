#include <unistd.h>

int main() {
    while (true) {
        sleep(1);
    }
    return 0;
}

#if 0
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <sys/socket.h>
#include <netinet/in.h>

#define PORT 12800

int main() {
    int server = socket(AF_INET, SOCK_STREAM, 0);
    if (server < 0) return 1;

    int opt = 1;
    setsockopt(server, SOL_SOCKET, SO_REUSEADDR,
               &opt, sizeof(opt));

    struct sockaddr_in addr = {};
    addr.sin_family = AF_INET;
    addr.sin_port = htons(PORT);
    addr.sin_addr.s_addr = INADDR_ANY;

    if (bind(server, (struct sockaddr*)&addr,
             sizeof(addr)) < 0) {
        close(server);
        return 1;
    }

    if (listen(server, 4) < 0) {
        close(server);
        return 1;
    }

    while (true) {
        int client = accept(server, NULL, NULL);
        if (client < 0) continue;

        char buffer[4096] = {};
        int received = recv(client, buffer,
                            sizeof(buffer)-1, 0);

        if (received > 0) {
            const char* body =
                "{\"status\":\"success\","
                "\"name\":\"PlayZone Installer\","
                "\"version\":\"0.1.0\"}";

            char response[1024];

            snprintf(response, sizeof(response),
                "HTTP/1.1 200 OK\r\n"
                "Content-Type: application/json\r\n"
                "Content-Length: %zu\r\n"
                "Connection: close\r\n\r\n%s",
                strlen(body), body);

            send(client, response,
                 strlen(response), 0);
        }

        close(client);
    }

    close(server);
    return 0;
}
#endif
