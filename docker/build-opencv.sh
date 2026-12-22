#!/usr/bin/env bash
if [[ -e build.env ]]; then
    shopt -s expand_aliases
    source build.env
fi

source utility.env

export BUILD_DIR="${CV_BUILD}/.."

# github's codeload sometimes answers 429 Too Many Requests on shared CI runners;
# retry with a pause instead of failing the whole build
download() {
    for attempt in 1 2 3 4 5 6; do
        wget -O "$2" "$1" && return 0
        echo "download failed (attempt ${attempt}), retrying in 60s"
        sleep 60
    done
    return 1
}

# this is different for mingw; we don't have
# a make install that puts things in usual places
# so we have this CV_BUILD directory for them
pkg_begin opencv-${CV_VERSION} &&
    mkdir -p "${CV_BUILD}" &&
    cd "${CV_BUILD}/.." &&
    download "https://github.com/opencv/opencv/archive/${CV_VERSION}.zip" "${CV_VERSION}.zip" &&
    unzip -q "${CV_VERSION}.zip" &&
    rm "${CV_VERSION}.zip" &&
    (if [[ -f opencv.diff ]]; then cd "opencv-${CV_VERSION}/" && patch -p1 < ../opencv.diff; fi) &&
    cd "${CV_BUILD}" &&
step_configure &&
    cmake -G Ninja ${CV_OPTIONS} \
        -D CMAKE_BUILD_TYPE=Release \
        -D BUILD_ZLIB=OFF \
        -D WITH_OPENEXR=OFF \
        -D WITH_JASPER=OFF \
        -D WITH_TIFF=OFF \
        -D WITH_JPEG=OFF \
        -D WITH_PNG=OFF \
        -D ENABLE_FAST_MATH=1 \
        -D WITH_SSE41=ON \
        -D WITH_SSE42=ON \
        -D WITH_SSSE3=ON \
        -D BUILD_TESTS=OFF \
        -D BUILD_PERF_TESTS=OFF \
        -D BUILD_DOCS=OFF \
        -D BUILD_opencv_apps=OFF \
        -D BUILD_opencv_calib3d=OFF \
        -D BUILD_opencv_contrib=OFF \
        -D BUILD_opencv_core=ON \
        -D BUILD_opencv_features2d=ON \
        -D BUILD_opencv_flann=ON \
        -D BUILD_opencv_gpu=OFF \
        -D BUILD_opencv_highgui=OFF \
        -D BUILD_opencv_imgproc=ON \
        -D BUILD_opencv_legacy=OFF \
        -D BUILD_opencv_ml=OFF \
        -D BUILD_opencv_nonfree=OFF \
        -D BUILD_opencv_objdetect=OFF \
        -D BUILD_opencv_ocl=OFF \
        -D BUILD_opencv_photo=OFF \
        -D BUILD_opencv_stitching=OFF \
        -D BUILD_opencv_superres=OFF \
        -D BUILD_opencv_ts=OFF \
        -D BUILD_opencv_video=ON \
        -D BUILD_opencv_videostab=OFF \
        -D BUILD_opencv_java=OFF \
        -D BUILD_opencv_world=OFF \
        "../opencv-${CV_VERSION}/" &&
step_build &&
    ninja &&
    ${INSTALL_SUDO} ninja install &&
    rm -rf modules &&
pkg_end

