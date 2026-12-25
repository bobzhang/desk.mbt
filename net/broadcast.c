// What finding other machines in the network needs and core/async has not got.
#include <moonbit.h>
#include <stdint.h>
#include <string.h>

#ifdef _WIN32
int32_t desk_net_allow_broadcast(int32_t socket) {
  (void)socket;
  return -1;
}

moonbit_bytes_t desk_net_interfaces(void) { return moonbit_make_bytes(0, 0); }
#else
#include <ifaddrs.h>
#include <net/if.h>
#include <netinet/in.h>
#include <sys/socket.h>

int32_t desk_net_allow_broadcast(int32_t socket) {
  int on = 1;
  return setsockopt(socket, SOL_SOCKET, SO_BROADCAST, &on, sizeof on);
}

// The IPv4 address, netmask and broadcast address of each interface that is up,
// except the loopback, 4 bytes each in network order. The broadcast address is 0
// where there is none.
moonbit_bytes_t desk_net_interfaces(void) {
  enum { MOST = 64 };
  uint8_t found[MOST * 12];
  int count = 0;
  struct ifaddrs *all = NULL;
  if (getifaddrs(&all) == 0) {
    for (struct ifaddrs *one = all; one && count < MOST; one = one->ifa_next) {
      if (!one->ifa_addr || one->ifa_addr->sa_family != AF_INET ||
          !one->ifa_netmask || !(one->ifa_flags & IFF_UP) ||
          (one->ifa_flags & IFF_LOOPBACK))
        continue;
      uint8_t *to = found + count * 12;
      memset(to, 0, 12);
      memcpy(to, &((struct sockaddr_in *)one->ifa_addr)->sin_addr, 4);
      memcpy(to + 4, &((struct sockaddr_in *)one->ifa_netmask)->sin_addr, 4);
      if ((one->ifa_flags & IFF_BROADCAST) && one->ifa_dstaddr)
        memcpy(to + 8, &((struct sockaddr_in *)one->ifa_dstaddr)->sin_addr, 4);
      count++;
    }
    freeifaddrs(all);
  }
  moonbit_bytes_t result = moonbit_make_bytes(count * 12, 0);
  memcpy(result, found, count * 12);
  return result;
}
#endif
