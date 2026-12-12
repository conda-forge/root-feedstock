// The interpreter must see the flags ROOT is compiled with on macOS, which
// build_root.sh passes with ROOT_CLING_EXTRA_ARGS (patch 0033): conda-forge's
// libc++ is newer than the deployment target, so its availability annotations
// must be disabled as for ROOT's own code, and the deployment target must be
// the build's rather than the one LLVM was built for.
#include <cstdio>
#include <cstdlib>
#include <string>

#ifndef _LIBCPP_DISABLE_AVAILABILITY
#error "_LIBCPP_DISABLE_AVAILABILITY is not defined for the interpreter"
#endif
#ifndef __cpp_aligned_new
#error "aligned allocation is not available to the interpreter"
#endif

int test_macos_interpreter_flags(const char *deploymentTarget)
{
   // e.g. "11.0" -> 110000, as __ENVIRONMENT_MAC_OS_X_VERSION_MIN_REQUIRED__
   std::string target(deploymentTarget);
   auto dot = target.find('.');
   int major = std::atoi(target.substr(0, dot).c_str());
   int minor = dot == std::string::npos ? 0 : std::atoi(target.substr(dot + 1).c_str());
   int expected = major * 10000 + minor * 100;
   int actual = __ENVIRONMENT_MAC_OS_X_VERSION_MIN_REQUIRED__;
   std::printf("Interpreter deployment target: %d, expected: %d\n", actual, expected);
   if (actual != expected) {
      std::printf("The interpreter's deployment target differs from the build's\n");
      return 1;
   }
   return 0;
}
