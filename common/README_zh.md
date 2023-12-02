
**补丁说明**

**1、通用补丁**

device/board/opc/common/patches

编译白名单补丁：  
001-build.patch -> build  

树莓派4B启用CPU渲染与其他设备Mesa3D驱动修改补丁：  
002-graphic_2d.diff -> foundation/graphic/graphic_2d  


**2、设备补丁**

树莓派4B启用CPU渲染补丁：  
device/board/opc/rpi4/patches

001-fingerprint_auth.patch -> drivers/peripheral/audio  


poco f1 音频补丁：  
device/board/opc/beryllium/patches

001-audio.patch -> drivers/peripheral/audio  
