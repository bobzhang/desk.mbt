#include <stdio.h>
#include <moonbit.h>

// Shows each line at once, also when a program reads them and not a terminal.
MOONBIT_FFI_EXPORT void desk_host_flush_lines(void) {
  setvbuf(stdout, NULL, _IOLBF, 0);
}
