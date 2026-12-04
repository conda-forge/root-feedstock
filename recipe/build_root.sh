#!/bin/bash
set -x

# ROOT's install runs "python -O -m py_compile", which otherwise also writes
# optimised bytecode for the standard library modules it imports into $PREFIX.
export PYTHONDONTWRITEBYTECODE=1

if [[ "${target_platform}" == "linux-"* ]]; then
  # Conda's binary relocation can result in string changing which can result in errors like
  #   > $ root.exe -l -b -q -x root-feedstock/recipe/test.cpp++
  #   > powerpc64le-conda-linux-gnu-c++: error: missing filename after '-o'
  # https://gitter.im/conda-forge/conda-forge.github.io?at=61e18f469a3354540621b912
  export CXXFLAGS="${CXXFLAGS} -fno-merge-constants"
  export CFLAGS="${CFLAGS} -fno-merge-constants"
fi

if [[ "${target_platform}" == "linux-ppc64le" ]]; then
  export CXXFLAGS="${CXXFLAGS} -fplt"
  export CFLAGS="${CFLAGS} -fplt"
fi

# Manually set the deployment_target
# May not be very important but nice to do
OLDVERSIONMACOS='${MACOSX_VERSION}'
sed -i -e "s@${OLDVERSIONMACOS}@${MACOSX_DEPLOYMENT_TARGET}@g" \
    root-source/cmake/modules/SetUpMacOS.cmake

declare -a CMAKE_PLATFORM_FLAGS

Clang_DIR=${PREFIX}
Clang_DIR_BUILD=${BUILD_PREFIX}

clang_version_split=(${clang_version//./ })
CMAKE_PLATFORM_FLAGS+=("-DCLANG_RESOURCE_DIR_VERSION=${clang_version_split[0]}")
if [[ "${target_platform}" == linux* ]]; then
    rel=$(realpath --relative-to="$CONDA_PREFIX" "$CONDA_BUILD_SYSROOT")
    if [[ $rel == .* ]]; then
        echo "Error: Relative path starts with '.'"
        exit 1
    fi
    INSTALL_SYSROOT="$PREFIX/$rel"
    CMAKE_PLATFORM_FLAGS+=("-DRT_LIBRARY=${INSTALL_SYSROOT}/usr/lib/librt.so")

else
    CMAKE_PLATFORM_FLAGS+=("-DBLA_PREFER_PKGCONFIG=ON")
fi

if [[ "${target_platform}" == osx* ]]; then
    CXXFLAGS="${CXXFLAGS} -D_LIBCPP_DISABLE_AVAILABILITY"
    # The interpreter must see the same: conda-forge's libc++ is newer than the
    # deployment target, and without it cling would target the macOS version
    # LLVM was built for (patch 0033)
    CLING_EXTRA_ARGS="-D_LIBCPP_DISABLE_AVAILABILITY;-mmacosx-version-min=${MACOSX_DEPLOYMENT_TARGET}"
fi

mkdir -p build-dir
cd build-dir

# Remove -std=c++XX from build ${CXXFLAGS}
CXXFLAGS=$(echo "${CXXFLAGS}" | sed -E 's@-std=c\+\+[^ ]+@@g')
export CXXFLAGS

# The basics
if [ "${ROOT_CONDA_BUILD_TYPE-}" == "" ]; then
    CMAKE_PLATFORM_FLAGS+=("-DCMAKE_BUILD_TYPE=Release")
else
    CMAKE_PLATFORM_FLAGS+=("-DCMAKE_BUILD_TYPE=${ROOT_CONDA_BUILD_TYPE}")
fi
CMAKE_PLATFORM_FLAGS+=("-GNinja")
CMAKE_PLATFORM_FLAGS+=("-DCMAKE_INSTALL_PREFIX=${PREFIX}")
CMAKE_PLATFORM_FLAGS+=("-DCMAKE_PREFIX_PATH=${PREFIX}")

CMAKE_PLATFORM_FLAGS+=("-Dfail-on-missing=ON")
# TODO: Switch this on?
CMAKE_PLATFORM_FLAGS+=("-Dgnuinstall=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dshared=ON")
CMAKE_PLATFORM_FLAGS+=("-Dsoversion=ON")
CMAKE_PLATFORM_FLAGS+=("-DCMAKE_CXX_STANDARD=${ROOT_CXX_STANDARD}")
CMAKE_PLATFORM_FLAGS+=("-DTBB_ROOT_DIR=${PREFIX}")

# Disable all of the builtins
CMAKE_PLATFORM_FLAGS+=("-Dbuiltin_cfitsio=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dbuiltin_fftw3=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dbuiltin_freetype=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dbuiltin_ftgl=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dbuiltin_gl2ps=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dbuiltin_glew=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dbuiltin_gsl=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dbuiltin_lz4=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dbuiltin_lzma=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dbuiltin_nlohmannjson=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dbuiltin_openssl=OFF")
# TODO: Make external?
CMAKE_PLATFORM_FLAGS+=("-Dbuiltin_openui5=ON")
# ROOT 6.42 no longer falls back to the bundled civetweb (required by http) and
# no longer ships JSROOT (needed by webgui and http without network access), and
# conda-forge has neither. Their archives, and those of openui5, RenderCore,
# and clad, are recipe sources, so nothing is downloaded during the build.
CMAKE_PLATFORM_FLAGS+=("-DROOT_DOWNLOAD_DIR=${SRC_DIR}/root-downloads")
# Fail instead of downloading anything not provided as a recipe source (patch 0035)
CMAKE_PLATFORM_FLAGS+=("-Dforbid_downloads=ON")
CMAKE_PLATFORM_FLAGS+=("-Dbuiltin_civetweb=ON")
CMAKE_PLATFORM_FLAGS+=("-Dbuiltin_jsroot=ON")
CMAKE_PLATFORM_FLAGS+=("-Dbuiltin_pcre=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dbuiltin_tbb=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dbuiltin_unuran=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dbuiltin_vdt=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dbuiltin_xrootd=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dbuiltin_xxhash=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dbuiltin_zlib=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dbuiltin_zstd=OFF")

# Configure LLVM/Clang/Cling
CMAKE_PLATFORM_FLAGS+=("-Dbuiltin_llvm=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dbuiltin_clang=OFF")

if [[ "${target_platform}" == "${build_platform}" ]]; then
    CMAKE_PLATFORM_FLAGS+=("-DLLVM_CONFIG=${Clang_DIR}/bin/llvm-config")
    CMAKE_PLATFORM_FLAGS+=("-DLLVM_TABLEGEN_EXE=${Clang_DIR}/bin/llvm-tblgen")
else
    CMAKE_PLATFORM_FLAGS+=("-DLLVM_CONFIG=${Clang_DIR_BUILD}/bin/llvm-config")
    CMAKE_PLATFORM_FLAGS+=("-DLLVM_TABLEGEN_EXE=${Clang_DIR_BUILD}/bin/llvm-tblgen")
fi

CMAKE_PLATFORM_FLAGS+=("-Dbuiltin_cling=ON")
CMAKE_PLATFORM_FLAGS+=("-DCLING_BUILD_PLUGINS=ON")
CMAKE_PLATFORM_FLAGS+=("-Dclad=ON")

# Cling needs some minor patches to the LLVM sources, hackily apply them rather than rebuilding LLVM
# The following lines are used to avoid linking against LLVM during the build of ROOT, which is not supported.
# The setting is done globally by the LLVM CMake configuration and it overrides any other setting in our build
# For more details, see https://github.com/root-project/root/issues/18387 and https://github.com/llvm/llvm-project/pull/135570
sed -i "s@LLVM_LINK_LLVM_DYLIB yes@LLVM_LINK_LLVM_DYLIB no@g" "${Clang_DIR}/lib/cmake/llvm/LLVMConfig.cmake"
if [[ "${target_platform}" != "${build_platform}" ]]; then
    sed -i "s@LLVM_LINK_LLVM_DYLIB yes@LLVM_LINK_LLVM_DYLIB no@g" "${Clang_DIR_BUILD}/lib/cmake/llvm/LLVMConfig.cmake"
fi

# Cross compilation options
if [[ "${target_platform}" != "${build_platform}" ]]; then
    CMAKE_PLATFORM_FLAGS+=("-Dfound_urandom=ON")
    # FIXME: This is a hack...
    CMAKE_PLATFORM_FLAGS+=("-Druntime_cxxmodules=OFF")
    # The rootcling binaries built for the target are swapped for build-machine
    # ones below, relying on ninja not relinking them. With linker depfiles
    # ninja always considers libCling out of date and relinks rootcling.
    CMAKE_PLATFORM_FLAGS+=("-DCMAKE_LINK_DEPENDS_USE_LINKER=OFF")

    # Build rootcling_stage1 for the current platform
    cp "${SRC_DIR}/root-source/interpreter/cling/lib/Interpreter/CIFactory.cpp"{,.orig}
    sed -i "s@TODO_OVERRIDE_TARGET@\"--target=$(echo "${BUILD}" | sed 's@powerpc64le@ppc64le@g')\"@g" "${SRC_DIR}/root-source/interpreter/cling/lib/Interpreter/CIFactory.cpp"
    diff "${SRC_DIR}/root-source/interpreter/cling/lib/Interpreter/CIFactory.cpp"{.orig,} || true

    declare -a CMAKE_PLATFORM_FLAGS_BUILD

    # The build machine's sysroot, used by everything built for the build machine
    CONDA_BUILD_SYSROOT_BUILD=$CONDA_BUILD_SYSROOT

    if [[ "${target_platform}" == osx* ]]; then
        CMAKE_PLATFORM_FLAGS_BUILD+=("-DLLVM_CMAKE_PATH=${Clang_DIR_BUILD}/lib/cmake")
        clang_version_split=(${clang_version//./ })
        CMAKE_PLATFORM_FLAGS_BUILD+=("-DCLANG_RESOURCE_DIR_VERSION=${clang_version_split[0]}")
    elif [[ "${target_platform}" == linux* ]]; then
        CONDA_BUILD_SYSROOT_BUILD="${BUILD_PREFIX}/${BUILD}/sysroot"
    else
        echo "Unsupported cross-compilation target"
        exit 1
    fi

    # clad generates sources with its own clad-tblgen, which must run on the
    # build machine. Build it from clad's standalone utils/clad-tblgen project
    # against the build machine's LLVM and pass it on (patch 0022).
    mkdir -p "${SRC_DIR}/clad-native"
    tar -xzf "${SRC_DIR}/root-downloads/clad-2.5.tar.gz" -C "${SRC_DIR}/clad-native" --strip-components=1
    # The environment's compiler flags are for the target platform
    env -u CFLAGS -u CXXFLAGS -u CPPFLAGS -u LDFLAGS \
        CONDA_BUILD_SYSROOT="${CONDA_BUILD_SYSROOT_BUILD}" CMAKE_PREFIX_PATH="${BUILD_PREFIX}" \
        cmake -S "${SRC_DIR}/clad-native/utils/clad-tblgen" -B "${SRC_DIR}/clad-native/build" \
            -DCMAKE_BUILD_TYPE=Release \
            -DCMAKE_C_COMPILER="$CC_FOR_BUILD" \
            -DCMAKE_CXX_COMPILER="$CXX_FOR_BUILD" \
            -DLLVM_DIR="${Clang_DIR_BUILD}/lib/cmake/llvm"
    env -u CFLAGS -u CXXFLAGS -u CPPFLAGS -u LDFLAGS \
        CONDA_BUILD_SYSROOT="${CONDA_BUILD_SYSROOT_BUILD}" \
        cmake --build "${SRC_DIR}/clad-native/build" -- "-j${CPU_COUNT}"
    mkdir -p "${SRC_DIR}/native-tools"
    cp "$(find "${SRC_DIR}/clad-native/build" -type f -name clad-tblgen -perm -u+x | head -n 1)" "${SRC_DIR}/native-tools/"
    CMAKE_PLATFORM_FLAGS_BUILD+=("-DCLAD_TBLGEN=${SRC_DIR}/native-tools/clad-tblgen")
    CMAKE_PLATFORM_FLAGS+=("-DCLAD_TBLGEN=${SRC_DIR}/native-tools/clad-tblgen")
    CMAKE_PLATFORM_FLAGS_BUILD+=("-Dminimal=ON")
    CMAKE_PLATFORM_FLAGS_BUILD+=("-Dfail-on-missing=ON")
    CMAKE_PLATFORM_FLAGS_BUILD+=("-DCMAKE_BUILD_TYPE=Release")
    CMAKE_PLATFORM_FLAGS_BUILD+=("-DLLVM_CONFIG=${Clang_DIR_BUILD}/bin/llvm-config")
    CMAKE_PLATFORM_FLAGS_BUILD+=("-DLLVM_TABLEGEN_EXE=${Clang_DIR_BUILD}/bin/llvm-tblgen")
    CMAKE_PLATFORM_FLAGS_BUILD+=("-DCMAKE_CXX_STANDARD=${ROOT_CXX_STANDARD}")
    CMAKE_PLATFORM_FLAGS_BUILD+=("-DROOT_CLING_TARGET=all")
    CMAKE_PLATFORM_FLAGS_BUILD+=("-Dfound_urandom=ON")
    CMAKE_PLATFORM_FLAGS_BUILD+=("-DCMAKE_C_COMPILER=$CC_FOR_BUILD")
    CMAKE_PLATFORM_FLAGS_BUILD+=("-DCMAKE_CXX_COMPILER=$CXX_FOR_BUILD")
    CMAKE_PLATFORM_FLAGS_BUILD+=("-Dbuiltin_llvm=OFF")
    CMAKE_PLATFORM_FLAGS_BUILD+=("-Dbuiltin_clang=OFF")
    CMAKE_PLATFORM_FLAGS_BUILD+=("-DCMAKE_C_FLAGS=$(echo $CFLAGS | sed s@$PREFIX@$BUILD_PREFIX@g | sed -E 's/(^| )-m[^=]+=[^ ]+//g')")
    CMAKE_PLATFORM_FLAGS_BUILD+=("-DCMAKE_CXX_FLAGS=$(echo $CXXFLAGS | sed s@$PREFIX@$BUILD_PREFIX@g | sed -E 's/(^| )-m[^=]+=[^ ]+//g')")
    CMAKE_PLATFORM_FLAGS_BUILD+=("-DCMAKE_EXE_LINKER_FLAGS=$(echo $LDFLAGS | sed s@$PREFIX@$BUILD_PREFIX@g)")
    CMAKE_PLATFORM_FLAGS_BUILD+=("-DCMAKE_MODULE_LINKER_FLAGS=$(echo $LDFLAGS | sed s@$PREFIX@$BUILD_PREFIX@g)")
    CMAKE_PLATFORM_FLAGS_BUILD+=("-DCMAKE_SHARED_LINKER_FLAGS=$(echo $LDFLAGS | sed s@$PREFIX@$BUILD_PREFIX@g)")
    CMAKE_PLATFORM_FLAGS_BUILD+=("-Druntime_cxxmodules=OFF")
    # The build machine's rootcling generates the target's dictionaries
    if [[ -n "${CLING_EXTRA_ARGS:-}" ]]; then
        CMAKE_PLATFORM_FLAGS_BUILD+=("-DROOT_CLING_EXTRA_ARGS=${CLING_EXTRA_ARGS}")
    fi

    if [[ "${target_platform}" == "linux-ppc64le" ]]; then
        mv "${CONDA_BUILD_SYSROOT}/usr/include/bits/wordsize.h"{,.orig}
        sed -E 's@(#if defined __powerpc64__)@#define __powerpc64__ 1\n#define _CALL_ELF 2\n\1@' \
            "${CONDA_BUILD_SYSROOT}/usr/include/bits/wordsize.h.orig" \
            > "${CONDA_BUILD_SYSROOT}/usr/include/bits/wordsize.h"
        diff "${CONDA_BUILD_SYSROOT}/usr/include/bits/wordsize.h"{.orig,} || true
    fi

    CMAKE_ARGS_BUILD=$(echo $CMAKE_ARGS | sed s@$PREFIX@$BUILD_PREFIX@g | sed s@${host_alias}@${build_alias}@g)

    CONDA_BUILD_SYSROOT="${CONDA_BUILD_SYSROOT_BUILD}" CMAKE_PREFIX_PATH="${BUILD_PREFIX}" \
        cmake "${SRC_DIR}/root-source" \
                -B "${SRC_DIR}/build-rootcling_stage1-xp" \
                -DCLING_CXX_PATH="$CXX_FOR_BUILD" \
                "${CMAKE_PLATFORM_FLAGS_BUILD[@]}" \
                ${CMAKE_ARGS_BUILD}

    # CppInterOp generates sources with its own cppinterop-tblgen. CMake only
    # substitutes the path of an executable target in custom commands when not
    # cross-compiling, and CMAKE_ARGS make every stage a cross-compile, so build
    # the tool for the build platform first and pass its path to all stages.
    CONDA_BUILD_SYSROOT="${CONDA_BUILD_SYSROOT_BUILD}"  \
        cmake --build "${SRC_DIR}/build-rootcling_stage1-xp" --target cppinterop-tblgen -- "-j${CPU_COUNT}"
    mkdir -p "${SRC_DIR}/native-tools"
    cp "$(find "${SRC_DIR}/build-rootcling_stage1-xp" -type f -name cppinterop-tblgen -perm -u+x | head -n 1)" "${SRC_DIR}/native-tools/"
    CMAKE_PLATFORM_FLAGS_BUILD+=("-DCPPINTEROP_TABLEGEN_EXE=${SRC_DIR}/native-tools/cppinterop-tblgen")
    CMAKE_PLATFORM_FLAGS+=("-DCPPINTEROP_TABLEGEN_EXE=${SRC_DIR}/native-tools/cppinterop-tblgen")
    CONDA_BUILD_SYSROOT="${CONDA_BUILD_SYSROOT_BUILD}" CMAKE_PREFIX_PATH="${BUILD_PREFIX}" \
        cmake "${SRC_DIR}/build-rootcling_stage1-xp" "${CMAKE_PLATFORM_FLAGS_BUILD[@]}"

    CONDA_BUILD_SYSROOT="${CONDA_BUILD_SYSROOT_BUILD}"  \
        cmake --build "${SRC_DIR}/build-rootcling_stage1-xp" --target rootcling_stage1 -- "-j${CPU_COUNT}"

    # Build rootcling for the current platform but that will target the host platform
    cp ${SRC_DIR}/root-source/interpreter/cling/lib/Interpreter/CIFactory.cpp{.orig,}
    sed -i "s@TODO_OVERRIDE_TARGET@\"--target=$(echo "${HOST}" | sed 's@powerpc64le@ppc64le@g')\"@g" ${SRC_DIR}/root-source/interpreter/cling/lib/Interpreter/CIFactory.cpp
    diff ${SRC_DIR}/root-source/interpreter/cling/lib/Interpreter/CIFactory.cpp{.orig,} || true

    CONDA_BUILD_SYSROOT="${CONDA_BUILD_SYSROOT_BUILD}" CMAKE_PREFIX_PATH="${BUILD_PREFIX}" \
        cmake "${SRC_DIR}/root-source" \
                -B "${SRC_DIR}/build-rootcling-xp" \
                -DCLING_CXX_PATH="$CXX" \
                "${CMAKE_PLATFORM_FLAGS_BUILD[@]}" \
                ${CMAKE_ARGS_BUILD}

    CONDA_BUILD_SYSROOT="${CONDA_BUILD_SYSROOT_BUILD}" \
        cmake --build "${SRC_DIR}/build-rootcling-xp" --target rootcling_stage1 -- "-j${CPU_COUNT}"
    mv "${SRC_DIR}/build-rootcling-xp/core/rootcling_stage1/src/rootcling_stage1"{,.orig}
    cp "${SRC_DIR}"/build-{rootcling_stage1,rootcling}-xp/"core/rootcling_stage1/src/rootcling_stage1"
    touch -r "${SRC_DIR}/build-rootcling-xp/core/rootcling_stage1/src/rootcling_stage1"{.orig,}
    CONDA_BUILD_SYSROOT="${CONDA_BUILD_SYSROOT_BUILD}" \
        cmake --build "${SRC_DIR}/build-rootcling-xp" --target rootcling -- "-j${CPU_COUNT}"
fi

Python_INCLUDE_DIR="$(python -c 'import sysconfig; print(sysconfig.get_path("include"))')"
Python_NumPy_INCLUDE_DIR="$(python -c 'import numpy;print(numpy.get_include())')"
CMAKE_PLATFORM_FLAGS+=("-DPython_EXECUTABLE:PATH=${PYTHON}")
CMAKE_PLATFORM_FLAGS+=("-DPython_INCLUDE_DIR:PATH=${Python_INCLUDE_DIR}")
CMAKE_PLATFORM_FLAGS+=("-DPython_NumPy_INCLUDE_DIR=${Python_NumPy_INCLUDE_DIR}")
CMAKE_PLATFORM_FLAGS+=("-DPython3_EXECUTABLE:PATH=${PYTHON}")
CMAKE_PLATFORM_FLAGS+=("-DPython3_INCLUDE_DIR:PATH=${Python_INCLUDE_DIR}")
CMAKE_PLATFORM_FLAGS+=("-DPython3_NumPy_INCLUDE_DIR=${Python_NumPy_INCLUDE_DIR}")
CMAKE_PLATFORM_FLAGS+=("-DCMAKE_INSTALL_PYTHONDIR=${SP_DIR}")
CMAKE_PLATFORM_FLAGS+=("-Dpyroot=ON")
CMAKE_PLATFORM_FLAGS+=("-Dtmva-pymva=ON")

# TMVA, the GPU part should be made standalone like PyROOT
CMAKE_PLATFORM_FLAGS+=("-Dtmva=ON")
CMAKE_PLATFORM_FLAGS+=("-Dtmva-cpu=ON")
CMAKE_PLATFORM_FLAGS+=("-Dtmva-gpu=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dcuda=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dcudnn=OFF")

# Enable other specific features
CMAKE_PLATFORM_FLAGS+=("-Dasimage=ON")
CMAKE_PLATFORM_FLAGS+=("-Dcurl=ON")
CMAKE_PLATFORM_FLAGS+=("-Ddataframe=ON")
CMAKE_PLATFORM_FLAGS+=("-Ddavix=ON")
CMAKE_PLATFORM_FLAGS+=("-Dfftw3=ON")
CMAKE_PLATFORM_FLAGS+=("-Dfitsio=ON")
CMAKE_PLATFORM_FLAGS+=("-Dgdml=ON")
CMAKE_PLATFORM_FLAGS+=("-Dgviz=ON")
CMAKE_PLATFORM_FLAGS+=("-Dhttp=ON")
CMAKE_PLATFORM_FLAGS+=("-Dimt=ON")
CMAKE_PLATFORM_FLAGS+=("-Dmathmore=ON")
CMAKE_PLATFORM_FLAGS+=("-Dmlp=ON")
CMAKE_PLATFORM_FLAGS+=("-Dopengl=ON")
CMAKE_PLATFORM_FLAGS+=("-Dpythia8=ON")
CMAKE_PLATFORM_FLAGS+=("-Droofit=ON")
CMAKE_PLATFORM_FLAGS+=("-Droot7=ON")
CMAKE_PLATFORM_FLAGS+=("-Dspectrum=ON")
CMAKE_PLATFORM_FLAGS+=("-Dsqlite=ON")
CMAKE_PLATFORM_FLAGS+=("-Dssl=ON")
CMAKE_PLATFORM_FLAGS+=("-Dtbb=ON")
CMAKE_PLATFORM_FLAGS+=("-Dvdt=ON")
CMAKE_PLATFORM_FLAGS+=("-Dwebgui=ON")
CMAKE_PLATFORM_FLAGS+=("-Dxml=ON")
CMAKE_PLATFORM_FLAGS+=("-Dxrootd=ON")

# Disable other specific features
CMAKE_PLATFORM_FLAGS+=("-Darrow=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dcefweb=OFF")
CMAKE_PLATFORM_FLAGS+=("-Ddcache=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dfcgi=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dfortran=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dmacos_native=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dmpi=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dunuran=OFF")
CMAKE_PLATFORM_FLAGS+=("-During=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dvecgeom=OFF")

# Developer only options
CMAKE_PLATFORM_FLAGS+=("-Dccache=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dcoverage=OFF")
CMAKE_PLATFORM_FLAGS+=("-Ddev=OFF")
CMAKE_PLATFORM_FLAGS+=("-Ddistcc=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dlibcxx=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dmemory_termination=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dtest_distrdf_pyspark=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dwin_broken_tests=OFF")
CMAKE_PLATFORM_FLAGS+=("-Dwinrtdebug=OFF")

# Platform specific options
if [[ "${target_platform}" == linux* ]]; then
    CMAKE_PLATFORM_FLAGS+=("-Dx11=ON")
else
    CMAKE_PLATFORM_FLAGS+=("-Dcocoa=ON")
fi

# Configure the tests
if [ "${ROOT_CONDA_RUN_GTESTS-}" = "1" ]; then
    CMAKE_PLATFORM_FLAGS+=("-Dtesting=ON")
    # Required for the tests to work correctly
    export LD_LIBRARY_PATH=$PREFIX/lib
else
    CMAKE_PLATFORM_FLAGS+=("-Dtesting=OFF")
fi
CMAKE_PLATFORM_FLAGS+=("-Droottest=OFF")

# Let the interpreter use the C/C++ standard library headers that its C++
# modules were built from, instead of whichever ones the environment has
CMAKE_PLATFORM_FLAGS+=("-Dbundle_system_headers=ON")
if [[ -n "${CLING_EXTRA_ARGS:-}" ]]; then
    CMAKE_PLATFORM_FLAGS+=("-DROOT_CLING_EXTRA_ARGS=${CLING_EXTRA_ARGS}")
fi
CMAKE_PLATFORM_FLAGS+=("-DCLING_CXX_PATH=$(which $CXX)")
CMAKE_PLATFORM_FLAGS+=("-DCLING_CXX_RLTV=$(basename $(which $CXX))")

# Now we can actually run CMake
cmake $CMAKE_ARGS "${CMAKE_PLATFORM_FLAGS[@]}" ${SRC_DIR}/root-source

if [[ "${target_platform}" != "${build_platform}" ]]; then
    # Build rootcling_stage1 then substitute the binary with the host version
    cmake --build . --target rootcling_stage1 -- "-j${CPU_COUNT}"
    mv core/rootcling_stage1/src/rootcling_stage1{,.orig}
    cp "${SRC_DIR}/build-rootcling_stage1-xp/core/rootcling_stage1/src/rootcling_stage1" core/rootcling_stage1/src/rootcling_stage1
    touch -r core/rootcling_stage1/src/rootcling_stage1{.orig,}
fi

if [[ "${target_platform}" != "${build_platform}" ]]; then
    # Build rootcling then substitute the binary with the host version
    cmake --build . --target rootcling -- "-j${CPU_COUNT}"
    mv bin/rootcling{,.orig}
    cp "${SRC_DIR}/build-rootcling-xp/bin/rootcling" bin/rootcling
    touch -r bin/rootcling{.orig,}
fi

cmake --build . -- "-j${CPU_COUNT}"

if [[ "${target_platform}" != "${build_platform}" ]]; then
    # Restore the original rootcling_stage1/rootcling binaries
    mv core/rootcling_stage1/src/rootcling_stage1{.orig,}
    mv bin/rootcling{.orig,}
fi

if [ "${ROOT_CONDA_RUN_GTESTS-}" = "1" ]; then
    # Run gtests, never fail as Jenkins will check the test results instead
    ctest "-j${CPU_COUNT}" -T test --no-compress-output \
        --exclude-regex '^(pyunittests-pyroot-numbadeclare|test-periodic-build|tutorial-pyroot-pyroot004_NumbaDeclare-py)$' \
        || true
    rm -rf "${HOME}/feedstock_root/Testing"
    cp -rp "Testing" "${HOME}/feedstock_root/"
fi

# Install without building: in cross builds the target-platform rootcling has
# been restored above and must not be run, which a rebuild could trigger.
cmake --install .

if [[ "${target_platform}" == "linux-ppc64le" ]]; then
    # Undo the wordsize.h hack above, also in the bundled copy of the sysroot's
    # headers (patch 0023). C++ modules are off in cross builds, so no module
    # records the hacked version.
    mv "${CONDA_BUILD_SYSROOT}/usr/include/bits/wordsize.h"{.orig,}
    bundled_wordsize="$(find "${PREFIX}/etc/cling/sysheaders" -path '*/usr/include/bits/wordsize.h')"
    if [[ -n "${bundled_wordsize}" ]]; then
        cp "${CONDA_BUILD_SYSROOT}/usr/include/bits/wordsize.h" "${bundled_wordsize}"
    fi
fi


# Remove thisroot.*
rm "${PREFIX}"/bin/thisroot.*
for suffix in sh csh fish; do
cp "${RECIPE_DIR}/thisroot" "${PREFIX}/bin/thisroot.${suffix}"
chmod +x "${PREFIX}/bin/thisroot.${suffix}"
done

# Install the jupyter kernel
mkdir -p "$PREFIX/share/jupyter/kernels"
cp -r "$PREFIX/etc/notebook/kernels/root" "$PREFIX/share/jupyter/kernels"

# Add the post activate/deactivate scripts
mkdir -p "${PREFIX}/etc/conda/activate.d"
cp "${RECIPE_DIR}/activate.sh" "${PREFIX}/etc/conda/activate.d/activate-root.sh"
cp "${RECIPE_DIR}/activate.csh" "${PREFIX}/etc/conda/activate.d/activate-root.csh"
cp "${RECIPE_DIR}/activate.fish" "${PREFIX}/etc/conda/activate.d/activate-root.fish"
mkdir -p "${PREFIX}/etc/conda/deactivate.d"
cp "${RECIPE_DIR}/deactivate.sh" "${PREFIX}/etc/conda/deactivate.d/deactivate-root.sh"
cp "${RECIPE_DIR}/deactivate.csh" "${PREFIX}/etc/conda/deactivate.d/deactivate-root.csh"
cp "${RECIPE_DIR}/deactivate.fish" "${PREFIX}/etc/conda/deactivate.d/deactivate-root.fish"
