#ifndef CUTILS_SOCKETS_H
#define CUTILS_SOCKETS_H

#include <stddef.h>
#include <string.h>
#include <sys/socket.h>
#include <sys/un.h>

#ifndef ANDROID_SOCKET_NAMESPACE_ABSTRACT
#define ANDROID_SOCKET_NAMESPACE_ABSTRACT 0
#endif

static inline int socket_local_server_bind(int s, const char *name, int namespace_id)
{
    struct sockaddr_un addr;
    size_t name_len;

    if (name == NULL || namespace_id != ANDROID_SOCKET_NAMESPACE_ABSTRACT) {
        return -1;
    }

    name_len = strlen(name);
    if (name_len + 1 > sizeof(addr.sun_path)) {
        return -1;
    }

    memset(&addr, 0, sizeof(addr));
    addr.sun_family = AF_UNIX;
    addr.sun_path[0] = '\0';
    memcpy(addr.sun_path + 1, name, name_len);

    return bind(s, (struct sockaddr *)&addr, offsetof(struct sockaddr_un, sun_path) + 1 + name_len);
}

#endif /* CUTILS_SOCKETS_H */
