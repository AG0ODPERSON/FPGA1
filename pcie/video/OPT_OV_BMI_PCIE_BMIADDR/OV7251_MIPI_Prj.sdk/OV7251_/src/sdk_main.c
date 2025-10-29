/*
 * sdk_main.c
 *
 *  Created on: 2023锟斤拷3锟斤拷31锟斤拷
 *      Author: Administrator
 */

#include "xparameters.h"
#include "stdio.h"
#include "sleep.h"
#include "xiicps.h"
#include "xaxivdma.h"
#include "xcsi.h"
#include "xil_cache.h"
//#include "xdphy_hw.h"

#include "PS_IIC.h"
#include "iic_ctrl.h"
#include "iic_io.h"


unsigned char FrameBuf[2][600][800] __attribute__ ((aligned(4096)));
unsigned char img_buf[480][640] __attribute__ ((aligned(4096)));


int VDMA_Init(void)
{
	XAxiVdma_WriteReg(XPAR_AXIVDMA_0_BASEADDR, XAXIVDMA_PARKPTR_OFFSET, 0x00);

	XAxiVdma_WriteReg(XPAR_AXIVDMA_0_BASEADDR, 0x00, 0x01);
	XAxiVdma_WriteReg(XPAR_AXIVDMA_0_BASEADDR, 0x5C, (unsigned int)(FrameBuf[0]));
	XAxiVdma_WriteReg(XPAR_AXIVDMA_0_BASEADDR, 0x60, (unsigned int)(FrameBuf[1]));
	XAxiVdma_WriteReg(XPAR_AXIVDMA_0_BASEADDR, 0x58, 800);
	XAxiVdma_WriteReg(XPAR_AXIVDMA_0_BASEADDR, 0x54, 800);
	XAxiVdma_WriteReg(XPAR_AXIVDMA_0_BASEADDR, 0x50, 600);


	XAxiVdma_WriteReg(XPAR_AXIVDMA_0_BASEADDR, 0x30, 0x03);
	XAxiVdma_WriteReg(XPAR_AXIVDMA_0_BASEADDR, 0xA0, 480);
	XAxiVdma_WriteReg(XPAR_AXIVDMA_0_BASEADDR, 0xA4, 640);
	XAxiVdma_WriteReg(XPAR_AXIVDMA_0_BASEADDR, 0xA8, 800);
	XAxiVdma_WriteReg(XPAR_AXIVDMA_0_BASEADDR, 0xAC, (unsigned int)(FrameBuf[0]));
	XAxiVdma_WriteReg(XPAR_AXIVDMA_0_BASEADDR, 0xB0, (unsigned int)(FrameBuf[1]));

	return 0;
}

unsigned char Buffer4K[4096]={0};
unsigned RevCnt=0;
int main(void)
{
	unsigned int WrFrmStore_r0=0, WrFrmStore_r1=0;

	xil_printf("Application start!\r\n");

	//SD_Init();

	for(int c=0; c<800; c++)
		FrameBuf[0][100][c] = 0x4f;
	for(int c=0; c<800; c++)
		FrameBuf[0][200][c] = 0x8f;
	for(int c=0; c<800; c++)
		FrameBuf[0][300][c] = 0xcf;

	Xil_DCacheFlushRange((unsigned int)(FrameBuf[0][0]), 2*600*800);

	XCsi_BitReset(XPAR_CSISS_0_BASEADDR,
				XCSI_CCR_OFFSET, XCSI_CCR_SOFTRESET_MASK);


	XCsi_BitSet(XPAR_CSISS_0_BASEADDR, XCSI_CCR_OFFSET,
					XCSI_CCR_COREENB_MASK);


	VDMA_Init();

	if(OV7251_Init()==0)
	{
		xil_printf("OV7251 is detected!\r\n");
	}

	if(OPT4001_Init()==0)
	{
		xil_printf("OPT4001 is detected!\r\n");
	}

	OPT4001_lux();       //该函数返回光强，根据光强确定摄像头曝光率。
	/*
	usleep(1000000);
	while(1)
	{
		WrFrmStore_r0 = XAxiVdma_ReadReg(XPAR_AXIVDMA_0_BASEADDR, XAXIVDMA_PARKPTR_OFFSET);
		if(WrFrmStore_r0 != 0)
		{
			WrFrmStore_r1 = WrFrmStore_r0;
			Xil_DCacheInvalidateRange((unsigned int)(FrameBuf[0][0]), 2*480*640);

			for(int r=0; r<480; r++)
			for(int c=0; c<640; c++)
				img_buf[r][c] = FrameBuf[0][r][c];

			SD_WriteFile("PIC.bin", img_buf, 480*640);

			break;
		}
	}
	*/

	while(1)
	{
		WrFrmStore_r0 = XAxiVdma_ReadReg(XPAR_AXIVDMA_0_BASEADDR, XAXIVDMA_PARKPTR_OFFSET);
		if(WrFrmStore_r1 != WrFrmStore_r0)
		{
			WrFrmStore_r1 = WrFrmStore_r0;
			xil_printf("A \n");
			Xil_DCacheInvalidateRange((unsigned int)(FrameBuf[0][0]), 2*600*800);
		}
		usleep(10000);

	}
}
