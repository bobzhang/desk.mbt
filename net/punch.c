// What connecting from a port that is in use needs and core/async has not got.
// All sockets are IPv4, and addresses are in host order.
#include <moonbit.h>
#include <stdint.h>

#ifdef _WIN32
int32_t desk_net_share_port(int32_t s) { (void)s; return -1; }
int32_t desk_net_socket(uint32_t ip, int32_t port) { (void)ip; (void)port; return -1; }
int32_t desk_net_dial(int32_t s, uint32_t ip, int32_t port) { (void)s; (void)ip; (void)port; return -1; }
int32_t desk_net_dialed(int32_t s) { (void)s; return -1; }
int32_t desk_net_listen(int32_t s) { (void)s; return -1; }
int32_t desk_net_accept(int32_t s) { (void)s; return -1; }
int64_t desk_net_peer(int32_t s) { (void)s; return -1; }
int64_t desk_net_here(int32_t s) { (void)s; return -1; }
void desk_net_close(int32_t s) { (void)s; }
#else
#include <arpa/inet.h>
#include <errno.h>
#include <fcntl.h>
#include <netinet/in.h>
#include <netinet/tcp.h>
#include <poll.h>
#include <string.h>
#include <sys/socket.h>
#include <unistd.h>

static struct sockaddr_in address(uint32_t ip, int32_t port) {
  struct sockaddr_in a;
  memset(&a, 0, sizeof a);
  a.sin_family = AF_INET;
  a.sin_addr.s_addr = htonl(ip);
  a.sin_port = htons((uint16_t)port);
  return a;
}

static int prepare(int s) {
  int on = 1;
  setsockopt(s, IPPROTO_TCP, TCP_NODELAY, &on, sizeof on);
#ifdef SO_NOSIGPIPE
  setsockopt(s, SOL_SOCKET, SO_NOSIGPIPE, &on, sizeof on);
#endif
  if (fcntl(s, F_SETFD, FD_CLOEXEC) != 0) return -1;
  int flags = fcntl(s, F_GETFL);
  return flags < 0 ? -1 : fcntl(s, F_SETFL, flags | O_NONBLOCK);
}

// Every socket at a port has to agree to share it.
int32_t desk_net_share_port(int32_t s) {
  int on = 1;
  if (setsockopt(s, SOL_SOCKET, SO_REUSEADDR, &on, sizeof on) != 0) return -1;
  return setsockopt(s, SOL_SOCKET, SO_REUSEPORT, &on, sizeof on);
}

// A socket at this address and port, or -1. Zeros leave the choice to the system.
int32_t desk_net_socket(uint32_t ip, int32_t port) {
  int s = socket(AF_INET, SOCK_STREAM, 0);
  if (s < 0) return -1;
  struct sockaddr_in here = address(ip, port);
  if (prepare(s) != 0 || desk_net_share_port(s) != 0 ||
      bind(s, (struct sockaddr *)&here, sizeof here) != 0) {
    close(s);
    return -1;
  }
  return s;
}

// Starts to connect. 0, or -1 if that failed at once.
int32_t desk_net_dial(int32_t s, uint32_t ip, int32_t port) {
  struct sockaddr_in there = address(ip, port);
  if (connect(s, (struct sockaddr *)&there, sizeof there) == 0) return 0;
  return errno == EINPROGRESS ? 0 : -1;
}

// 1 once connected, 0 while connecting, -1 if it failed.
int32_t desk_net_dialed(int32_t s) {
  struct pollfd wait = {s, POLLOUT, 0};
  if (poll(&wait, 1, 0) <= 0) return 0;
  int error = 0;
  socklen_t size = sizeof error;
  if (getsockopt(s, SOL_SOCKET, SO_ERROR, &error, &size) != 0 || error) return -1;
  struct sockaddr_in there;
  size = sizeof there;
  return getpeername(s, (struct sockaddr *)&there, &size) == 0 ? 1 : -1;
}

int32_t desk_net_listen(int32_t s) { return listen(s, 16); }

// Who is waiting, or -1 if nobody is.
int32_t desk_net_accept(int32_t s) {
  int one = accept(s, NULL, NULL);
  if (one < 0) return -1;
  if (prepare(one) != 0) {
    close(one);
    return -1;
  }
  return one;
}

// Our own end, as `desk_net_peer` has the other one.
int64_t desk_net_here(int32_t s) {
  struct sockaddr_in here;
  socklen_t size = sizeof here;
  if (getsockname(s, (struct sockaddr *)&here, &size) != 0) return -1;
  return (int64_t)ntohl(here.sin_addr.s_addr) * 65536 + ntohs(here.sin_port);
}

// The other end: 65536 times its address, plus its port. -1 if there is none.
int64_t desk_net_peer(int32_t s) {
  struct sockaddr_in there;
  socklen_t size = sizeof there;
  if (getpeername(s, (struct sockaddr *)&there, &size) != 0) return -1;
  return (int64_t)ntohl(there.sin_addr.s_addr) * 65536 + ntohs(there.sin_port);
}

void desk_net_close(int32_t s) { close(s); }
#endif

// The library's type for a socket is the number itself.
int32_t desk_net_as_fd(int32_t s) { return s; }
