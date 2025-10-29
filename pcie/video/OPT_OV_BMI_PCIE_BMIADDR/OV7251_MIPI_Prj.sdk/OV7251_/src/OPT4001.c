#include <stdio.h>
#include "platform.h"
#include "xil_printf.h"
#include "xparameters.h"
#include "xiicps.h"
#include "sleep.h"
#include "PS_IIC.h"




int OPT4001_Init(void)
{
    init_platform();
    PS_IIC_Init(&Iic,IIC_DEVICE_ID,100000);//³õÊ¼»¯Iic
    print("Hello World\n\r");
//    int a;
//    a = PS_IIC_Read_Reg(&Iic,0x8A>>1, REG8, 0x09);
//    a = PS_IIC_Read_Reg(&Iic,0x8A>>1, REG8, 0x0A);
//    a = PS_IIC_Read_Reg(&Iic,0x8A>>1, REG8, 0x00);
    PS_IIC_Write_Reg(&Iic,0x8A>>1, REG8, 0x0A, 0x32F3);
    usleep(2);
    print("Hello World!!!!\n\r");
    cleanup_platform();
    return 0;
}




u32 OPT4001_lux(void)
{
    u16 RD_DATA[2];
    u32 lux;
    u32 mantissa;
    RD_DATA[0] = PS_IIC_Read_Reg(&Iic,0x8A>>1, REG8, 0x00);
    RD_DATA[1] = PS_IIC_Read_Reg(&Iic,0x8A>>1, REG8, 0x01);
    mantissa = ((RD_DATA[0]&0x0FFF)<<8) + (RD_DATA[1] >> 8);
    lux = (mantissa << (RD_DATA[0] >> 12))*400*(RD_DATA[0] >> 12)-6;
    return lux;
}
