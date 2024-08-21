#!/bin/bash
# Copyright (c) 2024 Diemit <598757652@qq.com>
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

set -e

ROOT_DIR=$(cd $(dirname $0);cd ../../../../../; pwd)
export PRODUCT_PATH=/home/diemit/ohos_40/vendor/opc/rpi4
export DEVICE_COMPANY=opc
export DEVICE_NAME=rpi4
export PRODUCT_COMPANY=opc

KERNEL_SRC_TMP_PATH=${ROOT_DIR}/out/kernel/src_tmp/linux-5.10
KERNEL_OBJ_TMP_PATH=${ROOT_DIR}/out/kernel/OBJ/linux-5.10
KERNEL_SOURCE=${ROOT_DIR}/kernel/linux/linux-5.10
# KERNEL_PATCH_PATH=${ROOT_DIR}/device/board/hihope/dayu210/kernel/kernel_patch/linux-5.10
KERNEL_PATCH=${ROOT_DIR}/device/board/${PRODUCT_COMPANY}/${DEVICE_NAME}/patches/rpi4.patch
# HDF_PATCH=${ROOT_DIR}/device/board/hihope/dayu210/kernel/kernel_patch/linux-5.10/dayu210_patch/hdf.patch
KERNEL_CONFIG_FILE=${ROOT_DIR}/device/board/opc/rpi4/kernel/configs/bcm2711_oh_defconfig

rm -rf ${KERNEL_SRC_TMP_PATH}
mkdir -p ${KERNEL_SRC_TMP_PATH}

# rm -rf ${KERNEL_OBJ_TMP_PATH}
mkdir -p ${KERNEL_OBJ_TMP_PATH}
export KBUILD_OUTPUT=${KERNEL_OBJ_TMP_PATH}

echo "cp kernel source"
cp -arf ${KERNEL_SOURCE}/* ${KERNEL_SRC_TMP_PATH}/

cd ${KERNEL_SRC_TMP_PATH}

#HDF patch
# echo "HDF patch"
# bash ${ROOT_DIR}/drivers/hdf_core/adapter/khdf/linux/patch_hdf.sh ${ROOT_DIR} ${KERNEL_SRC_TMP_PATH} ${KERNEL_PATCH_PATH} ${DEVICE_NAME}

#kernel patch
patch -p1 < ${KERNEL_PATCH}

#config
cp -rf ${KERNEL_CONFIG_FILE} ${KERNEL_SRC_TMP_PATH}/arch/arm64/configs/bcm2711_oh_defconfig

MAKE="make CROSS_COMPILE=${ROOT_DIR}/prebuilts/gcc/linux-x86/aarch64/gcc-linaro-7.5.0-2019.12-x86_64_aarch64-linux-gnu/bin/aarch64-linux-gnu- "
MAKE+="CC=${ROOT_DIR}/prebuilts/clang/ohos/linux-x86_64/llvm/bin/clang "

${MAKE} ARCH=arm64 bcm2711_oh_defconfig
${MAKE} ARCH=arm64 Image.gz dtbs -j16

mkdir -p ${ROOT_DIR}/out/rpi4/packages/phone/images

cp -f ${KERNEL_OBJ_TMP_PATH}/arch/arm64/boot/Image.gz ${ROOT_DIR}/out/rpi4/packages/phone/images/Image.gz