#ifndef __PS_IIC_H__
#define __PS_IIC_H__

#include "xparameters.h"
#include "xiicps.h"
#include "xil_printf.h"
#include "sleep.h"
#include "stdio.h"

#define IIC_DEVICE_ID		XPAR_XIICPS_0_DEVICE_ID

//IIC时钟频率100KHz
#define IIC_SCLK_RATE		100000

#define	REG8	1
#define	REG16	2

// 定义SIL9022内部地址
#define	DEV_ADDR	    0xC0	//IIC写入时的地址字节数据，+1为读取


extern XIicPs Iic;/**IIC设备的实例化对象**/

void PS_IIC_Init(XIicPs *InstancePtr,u16 DeviceId,u32 FsclHz);
void PS_IIC_Write_Reg(XIicPs *InstancePtr,u8 SlaveID, u8 RegBIT, u16 reg, u16 dat);
u16 PS_IIC_Read_Reg(XIicPs *InstancePtr,u8 SlaveID, u8 RegBIT, u16 reg);
void PS_IIC_SeqWrite_Reg(XIicPs *InstancePtr,u8 SlaveID, u8 RegBIT, u16 reg, u8 *send_dat, u32 send_len);
void PS_IIC_SeqRead_Reg(XIicPs *InstancePtr,u8 SlaveID, u8 RegBIT, u16 reg,u8 *recv_data,u32 recv_len);

int OV7251_Init(void);
int OPT4001_Init(void);
u32 OPT4001_lux(void);
#endif
