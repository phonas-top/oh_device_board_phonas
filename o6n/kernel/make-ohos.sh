#!/bin/bash

set -e

export PATH=${ROOT_DIR}/prebuilts/clang/ohos/linux-x86_64/llvm/bin/:${ROOT_DIR}/prebuilts/gcc/linux-x86/aarch64/gcc-linaro-7.5.0-2019.12-x86_64_aarch64-linux-gnu/bin/:${ROOT_DIR}/prebuilts/develop_tools/pahole/bin/:$PATH
IMAGE_SIZE=64  # 64M
IMAGE_BLOCKS=4096

CPUs=`sed -n "N;/processor/p" /proc/cpuinfo|wc -l`
MAKE="make CROSS_COMPILE=aarch64-linux-gnu- LLVM=1 LLVM_IAS=1"
BUILD_PATH=boot_linux
EXTLINUX_PATH=${BUILD_PATH}/extlinux
EXTLINUX_CONF=${EXTLINUX_PATH}/extlinux.conf
TOYBRICK_DTB=toybrick.dtb
if [ ${KBUILD_OUTPUT} ]; then
	OBJ_PATH=${KBUILD_OUTPUT}/
fi

ID_MODEL=1
ID_ARCH=2
ID_UART=3
ID_DTB=4
ID_IMAGE=5
ID_CONF=6

model_list=(
	"o6n  arm64 0xfe660000 dtbs  Image o6n_oh_defconfig"
)


function help()
{
	echo "Usage: ./make-ohos.sh {BOARD_NAME}"
	echo "e.g."
	for i in "${model_list[@]}"; do
		echo "  ./make-ohos.sh $(echo $i | awk '{print $1}')"
	done
}


function make_kernel_image()
{
	arch=$1
	conf=$2
	dtb=$3
	image=$4
	
	${MAKE} ARCH=${arch} ${conf}
	
	if [ $? -ne 0 ]; then
		echo "FAIL: ${MAKE} ARCH=${arch} ${conf}"
		return -1
	fi

	${MAKE} ARCH=${arch} modules_prepare
	if [ $? -ne 0 ]; then
		echo "FAIL: ${MAKE} ARCH=${arch} modules_prepare"
		return -2
	fi

	${MAKE} ARCH=${arch} ${dtb} -j${CPUs}
	if [ $? -ne 0 ]; then
		echo "FAIL: ${MAKE} ARCH=${arch} ${dtb}"
		return -2
	fi
    
	KCFLAGS="-Wno-implicit-function-declaration"
	${MAKE} ARCH=${arch} KCFLAGS="${KCFLAGS}" ${image} -j${CPUs}
	if [ $? -ne 0 ]; then
		echo "FAIL: ${MAKE} ARCH=${arch} ${image}"
		return -2
	fi

	${MAKE} ARCH=${arch} modules -j${CPUs}
	if [ $? -ne 0 ]; then
		echo "FAIL: ${MAKE} ARCH=${arch} modules"
		return -2
	fi

	return 0
}

function make_boot_linux()
{
	arch=${!ID_ARCH}
	uart=${!ID_UART}
	dtb=${!ID_DTB}
	image=${!ID_IMAGE}
	conf=${!ID_CONF}
	if [ ${arch} == "arm" ]; then
		dtb_path=arch/arm/boot/dts
	else
		dtb_path=arch/arm64/boot/dts/cix
	fi

	rm -rf ${BUILD_PATH}
	make_kernel_image ${arch} ${conf} ${dtb} ${image}
	if [ $? -ne 0 ]; then
		exit 1
	fi
}

ramdisk_flag=$2
found=0
for i in "${model_list[@]}"; do
	if [ "$(echo $i | awk '{print $1}')" == "$1" ]; then
		make_boot_linux $i
		found=1
	fi
done
