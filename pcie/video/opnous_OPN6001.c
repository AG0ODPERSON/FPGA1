/**
 *
 * @author QYuanLAB
 * @brief IC OPN6002
 * @par 
 * @note 
 * @param
 * @note
 *
 */
 

#include <stdbool.h>
#include "gd32e50x.h"
#include "FreeRTOS.h"
#include "semphr.h"
#include "usec_time.h"
#include "led.h"
#include "uart3.h"
#include "usart5.h"

#include "config.h"
#include "static_mem.h"

#include "i2cdev.h"
#include "opnous_OPN6001.h"
extern bool enableOPN6001_working;
extern bool enableOPN6001_print;
static bool isInit;
static uint8_t opn6002Address = 0x53;
static uint8_t opn6001R[300]   = {0x00};
static uint8_t opn6001W[100]   = {0x00};	
static void opnousOPN6002_Task(void *pvParameters);

bool opnous6002DataFlag = true;  /*  opnous 6002  data  all zero   opnous6002DataFlag == false  default   true */

static xQueueHandle opn6002queue;
STATIC_MEM_QUEUE_ALLOC(opn6002queue, 1, 100);


#define LITTLE_TO_BIG_ENDIAN(data)                                                                 \
    (((data << 24) & 0xff000000) | ((data << 8) & 0x00ff0000) | ((data >> 8) & 0x0000ff00) |       \
     ((data >> 24) & 0x000000ff))

typedef struct
{
		uint8_t fps;          // set fps
		uint8_t out_if;       // Data output interface: 0-no output, 1-UART, 2-SPI, 4-MIPI
		uint8_t out_mode;     // Output mode setting: 0-output Depth, 1-output Depth+IR
		uint8_t roi_ul_x;     // X of the higher left coordinate of the ROI region
		uint8_t roi_ul_y;     // Y of the higher left coordinate of the ROI region
		uint8_t roi_br_x;     // X of the lower right coordinate of the ROI region
		uint8_t roi_br_y;     // Y of the lower right coordinate of the ROI region
		uint8_t binning_mode; // Binning mode setting￡o
													// 0-Binning closed,
													// 1-Binning in the 2 by 2 region
													// 2-Binning in the 4 by 4 region
		uint8_t uart_bps;     // Baud rate setting, baud rate table (0-7)￡o4800/9600/57600/
													// 115200(default)/230400/460800/921600/1843200
		uint8_t reserved[2];  // Two bytes are reserved to keep four bytes aligned
		uint8_t ap_confirm;   // AP Confirm, 0￡oset￡?1￡oConfirm
} __attribute__((packed)) DragonflyISPInitSet;

typedef struct
{
		uint32_t size;
		uint16_t cmd;
		uint8_t cam_id;
		uint8_t checksum;
} __attribute__((packed)) MsgHead;

typedef struct
{
		MsgHead msg_head;
		uint32_t buffer[256];
} __attribute__((packed)) MsgBody;

static DragonflyISPInitSet isp_init_param_;

#define DATA_BASE_ADDRESS     0x20000000
#define DATA_OFFSET_ADDRESS   0xE3AC
#define DATA_ADDRESS_LENGTH   40000
#define DATA_MIN_LENGTH       1250
#define DATA_HEAD_LENGTH      20
#define DATA_TAIL_LENGTH      2
#define DATA_HEAD_INFO_LENGTH 16

#define IDEL_STATE            0x12341234
#define BUSY_STATE            0x8008ffff

#define PACKAGE_REC_HEAD1     0xCC
#define PACKAGE_REC_HEAD2     0xA0
#define PACKAGE_REC_END       0xDD

#define ROI_UP_LEFT_X         0
#define ROI_UP_LEFT_Y         0
#define ROI_BTM_RIGHT_X       99
#define ROI_BTM_RIGHT_Y       99

//#define ROI_UP_LEFT_X         45
//#define ROI_UP_LEFT_Y         45
//#define ROI_BTM_RIGHT_X       55
//#define ROI_BTM_RIGHT_Y       55

static bool flag = false;

#define DRAG_IDLE_REG         0x40003004
#define DRAG_STA_REG          0x40003000
#define DRAG_DAT_REG          0x40007000

static	uint8_t software_reset[48] = {0x40, 0x00, 0xE0, 0x10, 0xFF, 0xFF, 0xFF, 0xFE, 0xFF, 0xFF, 0xFF, 0xFF,  /* Software reset (write register)   0xFF, 0xFF, 0xFF, 0xFF, */
		                            0x40, 0x00, 0xE0, 0x0C, 0x00, 0x00, 0x00, 0x00, 0xFF, 0xFF, 0xFF, 0xFF,  /* 0xFF, 0xFF, 0xFF, 0xFF, */
                                0x40, 0x00, 0xE0, 0x0C, 0x00, 0x00, 0x00, 0x01, 0xFF, 0xFF, 0xFF, 0xFF,
                                0x40, 0x00, 0xE0, 0x0C, 0x00, 0x00, 0x00, 0x00, 0xFF, 0xFF, 0xFF, 0xFF,};	
	
static 	uint8_t       ISPreset[48] = {0x40, 0x00, 0xE0, 0x00, 0x80, 0x08, 0x00, 0x82, 0xFF, 0xFF, 0xFF, 0xFF,   /* ISP initialization (write register) */
		                            0x40, 0x00, 0xE0, 0x04, 0x01, 0xFF, 0xFF, 0x00, 0xFF, 0xFF, 0xFF, 0xFF,   /* 0xFF, 0xFF, 0xFF, 0xFF, */
                                0x40, 0x00, 0xE0, 0x08, 0x00, 0x00, 0x00, 0x0F, 0xFF, 0xFF, 0xFF, 0xFF,
                                0x40, 0x00, 0xE0, 0x10, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF,};		

void opnousInitFunc(void);
/*******************************************************************************
 * @Function Name  : uint8_t DragonflyDev::SPII2CGetCheckSum(MsgHead *msg)
 * @Description    : Calculate the checksum
 * @Input          : MsgHead *msg
 * @Return         : checksum
 *******************************************************************************/
static uint8_t SPII2CGetCheckSum(MsgHead *msg)
{
    uint8_t sum = 0;
    msg->checksum = 0;
    uint8_t *ptr = (uint8_t *)msg;
    for(size_t i = 0; i < msg->size; i++)
    {
        sum += *ptr++;
    }

    return sum;
}

/**
 * @brief OPN6001 3DTOF  init
 * @note 
 * @param
 * @note
 *
 */
void opnousOpn6001_init(void)
{
	if(enableOPN6001_working)
	{
		xTaskCreate(opnousOPN6002_Task, OPNOUSOPN6001_TASK_NAME, OPNOUSOPN6001_TASK_STACKSIZE, 
					 NULL, OPNOUSOPN6001TASK_PRIO, NULL);
    opn6002queue         = STATIC_MEM_QUEUE_CREATE(opn6002queue);			
	}
	isInit = true;
}
/**
 * @brief OPN6001 3DTOF test
 * @note 
 * @param
 * @note
 *
 */
bool opnousOpn6001_test(void)
{

	if(enableOPN6001_working)
	{
		if(!isInit)
		{
      uart3Printf("GpsCasicTask Ok\n");
			return false;
		}
	vTaskDelay(5000);	                    //添加延时 延时初始化
	opnousInitFunc();
	
	uart3Printf("opnous init OK\n");
	uart3Printf("opnousOpn6001_test OK\n");

		
	}
		return true;
}	


/**
 * @brief OPN6002 3DTOF task
 * @note 
 * @param
 * @note
 *
 */
void opnousOPN6002_Task(void *pvParameters)
{
//	systemWaitStart();
	bool statue;
	bool DragISPBooting  = true;
	bool DragISPInit     = true;
	bool DragSetISPStart = true;
	uint16_t j           = 0x00;
	uint16_t sumCheck    = 0x00;
	vTaskDelay(5000);              //添加延时 延时初始化
	
	while(flag != true)
	{
		vTaskDelay(2000);
	}
	
	/* start frame */
	opn6001W[0] = 0x20;
	opn6001W[1] = 0x00;		
	opn6001W[2] = 0xE3;		
	opn6001W[3] = 0xAC;		
	opn6001W[4] = 0xFF;		
	opn6001W[5] = 0xFF;		
	opn6001W[6] = 0xFF;	
	opn6001W[7] = 0xFF;		
	uint16_t frame_len = 0x00;
	vTaskDelay(10);
  uint32_t check_sum = 0x00;
  uint16_t depthData[100] = {0x00};
  uint8_t  actualRows     = 0x00;
	uint8_t  actualColumns  = 0x00;
	uint16_t i = 0x00;
	uint8_t opn6001count = 0x00;
  uint8_t resultCount  = 0x00;
  print_log("opn6002 start work\n");
	while(1)
	{
		if(enableOPN6001_working)
		{
			vTaskDelay(50);
			statue |= i2cdevWrite(MASTER_I2C3_DEV, opn6002Address, sizeof(uint32_t) * 2,   opn6001W);
			statue |= i2cdevRead (MASTER_I2C3_DEV, opn6002Address, sizeof(uint32_t) * (5 + 50 + 4), opn6001R); //5 + 50 + 4
			/* Frame start flag, fixed pattern.0xCC 0xA0  Frame end flag, fixed pattern. 0xDD */
			if((opn6001R[10] == 0xA0) && (opn6001R[11] == 0xCC) && (opn6001R[230] == 0xDD)) 
			{
					check_sum     = 0x00;
					actualRows    = opn6001R[21];
					actualColumns = opn6001R[20];
					i = 0x00;
					for(j = 0x00; j < (actualRows * actualColumns * 2); j+=4)
					{
						check_sum     += opn6001R[0x1C + j + 0];  //IIC data offset 0x1C = 28
						check_sum     += opn6001R[0x1C + j + 1];  //IIC data offset 0x1C = 28
						check_sum     += opn6001R[0x1C + j + 2];  //IIC data offset 0x1C = 28
						check_sum     += opn6001R[0x1C + j + 3];  //IIC data offset 0x1C = 28			
						
						depthData[i+0] = ((opn6001R[0x1C + j + 2] << 8) + opn6001R[0x1C + j + 3])*2;
						depthData[i+1] = ((opn6001R[0x1C + j + 0] << 8) + opn6001R[0x1C + j + 1])*2;	
						i += 2;						
					}
					
					if((check_sum == 0x00) && ((resultCount <= 0x02)))
					{
						resultCount++;
					}
					else if((check_sum == 0x00) && (resultCount > 0x02))
					{
//						opnousInitFunc(); // ren init
						opnous6002DataFlag = false;
						uart3Printf("OPN6002 data all zero\n");
		        print_log("OPN6002 data all zero\n");
            continue;						
					}
					else
					{
						resultCount = 0x00;
					}
						

					if(opn6002queue != 0x00)
					{
						xQueueOverwrite(opn6002queue, depthData); 
					}
					
					__NOP();
					if(enableOPN6001_print)
					{
				    opn6001count++;
						if(opn6001count > 20)
						{
							 opn6001count = 0x00;
							 uart3Printf("OPN6002 \n");
							 print_log("OPN6002 \n");

							 for(i = 0; i< 100; i++)
							 {
									uart3Printf(" %d ",depthData[i]);
                  print_log(" %d ",depthData[i]);
									if((i>0) &&(i%10 == 0x09))
									{
										 uart3Printf(" \n");
										 print_log(" \n");

									}
								
							 }	
						}
					}					
			 }
       else
       {
				 print_log("opn6002 head error opn6001R[230] %d !\n",opn6001R[230]);
			 }				 
		}
		else
		{
			vTaskDelay(portMAX_DELAY);
		}
	}
}

/**
 * @brief OPN6001 opn6002getGetdata test
 * @note 
 * @param
 * @note
 *
 */
bool opn6002getGetdata(uint16_t * packet)
{
	if(!enableOPN6001_working)
		return false;
	if(xQueueReceive(opn6002queue, packet, 0) != pdPASS)
  {
		return false;
	}	
  return true;	
}

/**
 * @brief OPN6001 opnousInitFunc funtion
 * @note 
 * @param
 * @note
 *
 */
void opnousInitFunc(void)
{
	bool statue;
	bool DragISPBooting  = true;
	bool DragISPInit     = true;
	bool DragSetISPStart = true;
	uint16_t j           = 0x00;
	uint16_t sumCheck    = 0x00;
	vTaskDelay(100);

	MsgBody msg;
	uint32_t   num;
	uint32_t * value;
	uint32_t *pointer;
  vTaskDelay(500);									
	
	opn6001W[0] = 0x00;
	opn6001W[1] = 0x00;		
	opn6001W[2] = 0x00;		
	opn6001W[3] = 0x00;		
	opn6001W[4] = 0x00;		
	opn6001W[5] = 0x00;		
	opn6001W[6] = 0x00;	
	opn6001W[7] = 0x00;	

//  while(1)
//	{
//		statue |= i2cdevWrite(MASTER_I2C3_DEV, opn6002Address, 0x08, opn6001W);	
//		statue |= i2cdevRead (MASTER_I2C3_DEV, opn6002Address, 0x0C, opn6001R);
//		vTaskDelay(5);
//	}
	/* firse read statue default value != 0x00	*/													
  statue |= i2cdevWrite(MASTER_I2C3_DEV, opn6002Address, 0x08, opn6001W);									
	statue |= i2cdevRead (MASTER_I2C3_DEV, opn6002Address, 0x0C, opn6001R);
																
//	while(1)
//  {
//		sumCheck =  0x00;
//		for(uint8_t j = 0x00; j < sizeof(uint32_t) * (3 + 2);j++)
//			 sumCheck += opn6001R[j];	
//    if( sumCheck == (0x20+0xFC))		
//			break;
//		else
//			uart5Printf("OPN602 first data 0x%x\n",sumCheck);
//		vTaskDelay(10);
//	   /* firse read statue default value != 0x00	*/													
//    statue |= i2cdevWrite(MASTER_I2C3_DEV, opn6002Address, 0x08, opn6001W);									
//	  statue |= i2cdevRead (MASTER_I2C3_DEV, opn6002Address, 0x0C, opn6001R);	

//	}		
  vTaskDelay(10);
																
 if(DragISPBooting)
 {
		 /*
			* DragSwReset()-> SPII2CRegRd(0x00000000, &id) -> ret = SPII2CRegWr(adr_val[j], buf_reg[j]) -> ret = SPII2CCheckISPIsIDL();
			*  
			*
			*/
		 /* step 1 Software reset (write register) DragSwReset() */
			statue |= i2cdevWrite(MASTER_I2C3_DEV, opn6002Address, (2 + 1) * 4, &software_reset[00]); /* (len + 1) * 4  SPII2CRegWr send_i2c_words */
			vTaskDelay(10);
			statue |= i2cdevWrite(MASTER_I2C3_DEV, opn6002Address, (2 + 1) * 4, &software_reset[12]); /* write(fd_, (uint8_t *)buffer, (len + 1) * 4) != (len + 1) * 4) */
			vTaskDelay(10);
			statue |= i2cdevWrite(MASTER_I2C3_DEV, opn6002Address, (2 + 1) * 4, &software_reset[24]); 
			vTaskDelay(10);
			statue |= i2cdevWrite(MASTER_I2C3_DEV, opn6002Address, (2 + 1) * 4, &software_reset[36]); 													
			vTaskDelay(10);
												
			/* ISP reset (write register) DragISPBooting  ret = SPII2CRegWr(adr_val[j], buf_reg[j]); */
			/* ret = i2c_device_->send_i2c_words(DRAG_I2C_ADDR, LITTLE_TO_BIG_ENDIAN(addr), tx_data, 2); len  = 2 */
			statue |= i2cdevWrite(MASTER_I2C3_DEV, opn6002Address, ((2 + 1) * 4), &ISPreset[00]); 
			vTaskDelay(10);
			statue |= i2cdevWrite(MASTER_I2C3_DEV, opn6002Address, ((2 + 1) * 4), &ISPreset[12]); 
			vTaskDelay(10);
			statue |= i2cdevWrite(MASTER_I2C3_DEV, opn6002Address, ((2 + 1) * 4), &ISPreset[24]); 
			vTaskDelay(10);
			statue |= i2cdevWrite(MASTER_I2C3_DEV, opn6002Address, ((2 + 1) * 4), &ISPreset[36]); 		 
			vTaskDelay(10);
			/* ret = SPII2CCheckISPIsIDL(); SPII2CRegRd(DRAG_IDLE_REG, &status); DRAG_IDLE_REG = 0x40003004 */
			/* ret = i2c_device_->read_i2c_words(DRAG_I2C_ADDR, LITTLE_TO_BIG_ENDIAN(addr), rx_data, 3); */
			/* default value IDEL_STATE == 0x12341234 */
			opn6001W[0] = 0x40;
			opn6001W[1] = 0x00;		
			opn6001W[2] = 0x30;		
			opn6001W[3] = 0x04;		
	    opn6001W[4] = 0xFF;		
	    opn6001W[5] = 0xFF;		
	    opn6001W[6] = 0xFF;	
	    opn6001W[7] = 0xFF;		
      
      while(1)
      {
					statue |= i2cdevWrite(MASTER_I2C3_DEV, opn6002Address, sizeof(uint32_t) * 2,       opn6001W);								
			    statue |= i2cdevRead (MASTER_I2C3_DEV, opn6002Address, sizeof(uint32_t) * (3 + 2), opn6001R);
				  sumCheck =  0x00;
          for(uint8_t j = 0x00; j < sizeof(uint32_t) * (3 + 2);j++)
				     sumCheck += opn6001R[j];
				  if(sumCheck == (0x12+0x34+0x12+0x34))
						break;
		      vTaskDelay(20);
			}			

 }	 
	

 if(DragISPInit)
 {
			/* ONE STEP */
			/* ret = SPII2CCheckISPIsIDL(); SPII2CRegRd(DRAG_IDLE_REG, &status); DRAG_IDLE_REG = 0x40003004 */
			/* ret = i2c_device_->read_i2c_words(DRAG_I2C_ADDR, LITTLE_TO_BIG_ENDIAN(addr), rx_data, 3); */
		 /* default value IDEL_STATE == 0x12341234 */
			opn6001W[0] = 0x40;
			opn6001W[1] = 0x00;		
			opn6001W[2] = 0x30;		
			opn6001W[3] = 0x04;		
	    opn6001W[4] = 0xFF;		
	    opn6001W[5] = 0xFF;		
	    opn6001W[6] = 0xFF;	
	    opn6001W[7] = 0xFF;			
			statue |= i2cdevWrite(MASTER_I2C3_DEV, opn6002Address, sizeof(uint32_t) * 2,       opn6001W);								
			statue |= i2cdevRead (MASTER_I2C3_DEV, opn6002Address, sizeof(uint32_t) * (3 + 2), opn6001R);		 
			vTaskDelay(10);
			/* TWO STEP */
			isp_init_param_.out_if        = 0x02;  //DragonflyDev::DRAG_SPI_OUT;
			/* setp 2  SET range of FPS from 1 to 20 */
			isp_init_param_.fps          = 0x14;
			isp_init_param_.out_mode     = 0x00;  //
			isp_init_param_.roi_ul_x     = ROI_UP_LEFT_X;
			isp_init_param_.roi_ul_y     = ROI_UP_LEFT_Y;
			isp_init_param_.roi_br_x     = ROI_BTM_RIGHT_X;
			isp_init_param_.roi_br_y     = ROI_BTM_RIGHT_Y;
			isp_init_param_.binning_mode = 0x05;       //10*10 pixels DragonflyDev::DRAG_BINNING_MODE5
			isp_init_param_.uart_bps     = 0x03;       //DragonflyDev::DRAG_UART_115200;
			isp_init_param_.ap_confirm   = false;
		 
		 
			/* Set the value of the relevant parameter with the command  */
			value   = (uint32_t *)&isp_init_param_;
			pointer = (uint32_t *)&msg;		
			num = (sizeof(isp_init_param_) / 4);
			
			msg.msg_head.size = sizeof(MsgHead) + sizeof(uint32_t) * num;
			msg.msg_head.cmd = 0x8080;
			msg.msg_head.cam_id = 1;
			for(uint32_t i = 0; i < num; i++)
					msg.buffer[i] = value[i];	
			msg.msg_head.checksum = SPII2CGetCheckSum(&msg.msg_head);
			opn6001W[0] = 0x40;
			opn6001W[1] = 0x00;		
			opn6001W[2] = 0x70;		
			opn6001W[3] = 0x00;
			
			for(uint16_t i = 0x04;i < (0x18); i+=4) /* 0x18 = 24  test value */
			{
				opn6001W[i]   = (*pointer) >> 24;
				opn6001W[i+1] = (*pointer) >> 16;
				opn6001W[i+2] = (*pointer) >>  8;
				opn6001W[i+3] = (*pointer) >>  0;
				pointer++;
			}
			opn6001W[24] = 0xFF;
			opn6001W[25] = 0xFF;
			opn6001W[26] = 0xFF;
			opn6001W[27] = 0xFF;			
		 /*
			* ret = SPII2CSetCmdValue(DRAG_8080_ISP_INIT_SET, (uint32_t *)&isp_init_param_,sizeof(isp_init_param_) / 4);
			* SPII2CSetCmdValue(uint32_t cmd, uint32_t *value, uint32_t num)
			* SPII2CMultipleRegWr(uint32_t addr, uint32_t *data, uint32_t len)
			* ret = i2c_device_->send_i2c_words(DRAG_I2C_ADDR, LITTLE_TO_BIG_ENDIAN(addr), tx_data,len + 1);
			*                                     
			*/
			statue |= i2cdevWrite(MASTER_I2C3_DEV, opn6002Address, 0x1C , opn6001W);
			vTaskDelay(10);
			
			/* ret = SPII2CCheckISPCmdStatus(cmd); */
			/* SPII2CRegRd(DRAG_STA_REG, &cmd_status); */
			/* ret = i2c_device_->read_i2c_words(DRAG_I2C_ADDR, LITTLE_TO_BIG_ENDIAN(addr), rx_data, 3);  2??? */
			/* default value cmd = 0x8080  0x12341234*/
			opn6001W[0] = 0x40;
			opn6001W[1] = 0x00;		
			opn6001W[2] = 0x30;		
			opn6001W[3] = 0x04;		
	    opn6001W[4] = 0xFF;		
	    opn6001W[5] = 0xFF;		
	    opn6001W[6] = 0xFF;	
	    opn6001W[7] = 0xFF;	
			while(1)
			{
				  sumCheck = 0x00;
			    statue |= i2cdevWrite(MASTER_I2C3_DEV, opn6002Address, sizeof(uint32_t) * 2,       opn6001W);
			    statue |= i2cdevRead (MASTER_I2C3_DEV, opn6002Address, sizeof(uint32_t) * (3 + 2), opn6001R);	
          for(uint8_t j = 0x00; j < sizeof(uint32_t) * (3 + 2);j++)
				     sumCheck += opn6001R[j];
				  if(sumCheck == (0x12+0x34+0x12+0x34))
						break;
		      vTaskDelay(10);			
			}

			/* THREE STEP */
			/**********************************************************************************************/
			/* step 2  ret = SPII2CCheckISPCmdStatus(cmd); */
			/* ret = SPII2CCheckISPIsIDL(); SPII2CRegRd(DRAG_IDLE_REG, &status); DRAG_IDLE_REG = 0x40003004 */
			/* ret = i2c_device_->read_i2c_words(DRAG_I2C_ADDR, LITTLE_TO_BIG_ENDIAN(addr), rx_data, 3); */
			/* default value IDEL_STATE == 0x12341234 */
			opn6001W[0] = 0x40;
			opn6001W[1] = 0x00;		
			opn6001W[2] = 0x30;		
			opn6001W[3] = 0x00;		
	    opn6001W[4] = 0xFF;		
	    opn6001W[5] = 0xFF;		
	    opn6001W[6] = 0xFF;	
	    opn6001W[7] = 0xFF;		
			
      while(1)
			{
				  sumCheck = 0x00;
					statue |= i2cdevWrite(MASTER_I2C3_DEV, opn6002Address, sizeof(uint32_t) * 2,       opn6001W);								
				  statue |= i2cdevRead (MASTER_I2C3_DEV, opn6002Address, sizeof(uint32_t) * (3 + 2), opn6001R);				
				  vTaskDelay(10);	
          for(uint8_t j = 0x00; j < sizeof(uint32_t) * (3 + 2);j++)
				     sumCheck += opn6001R[j];
				  if(sumCheck == (0x12+0x34+0x12+0x34+0x80+0x80))
						break;				
			}
		
			
			/* default value IDEL_STATE == 0x12341234 */
			opn6001W[0] = 0x40;
			opn6001W[1] = 0x00;		
			opn6001W[2] = 0x30;		
			opn6001W[3] = 0x04;		
	    opn6001W[4] = 0xFF;		
	    opn6001W[5] = 0xFF;		
	    opn6001W[6] = 0xFF;	
	    opn6001W[7] = 0xFF;		
			
      while(1)
			{
				  
					statue |= i2cdevWrite(MASTER_I2C3_DEV, opn6002Address, sizeof(uint32_t) * 2,       opn6001W);								
				  statue |= i2cdevRead (MASTER_I2C3_DEV, opn6002Address, sizeof(uint32_t) * (3 + 2), opn6001R);				
				  vTaskDelay(10);
          sumCheck = 0x00;				
          for(uint8_t j = 0x00; j < sizeof(uint32_t) * (3 + 2);j++)
				     sumCheck += opn6001R[j];
				  if(sumCheck == (0x12+0x34+0x12+0x34))
						break;				
			}
			
			isp_init_param_.ap_confirm   = true;            //change 
			/* Set the value of the relevant parameter with the command  */
			value   = (uint32_t *)&isp_init_param_;
			pointer = (uint32_t *)&msg;		
			num = (sizeof(isp_init_param_) / 4);
			
			msg.msg_head.size = sizeof(MsgHead) + sizeof(uint32_t) * num;
			msg.msg_head.cmd = 0x8080;
			msg.msg_head.cam_id = 1;
			for(uint32_t i = 0; i < num; i++)
					msg.buffer[i] = value[i];	
			msg.msg_head.checksum = SPII2CGetCheckSum(&msg.msg_head);
			opn6001W[0] = 0x40;
			opn6001W[1] = 0x00;		
			opn6001W[2] = 0x70;		
			opn6001W[3] = 0x00;		
			for(uint16_t i = 0x04;i < (0x18); i+=4) /* 0x18 = 24  test value */
			{
				opn6001W[i]   = (*pointer) >> 24;
				opn6001W[i+1] = (*pointer) >> 16;
				opn6001W[i+2] = (*pointer) >>  8;
				opn6001W[i+3] = (*pointer) >>  0;
				pointer++;
			}
			opn6001W[24] = 0xFF;
			opn6001W[25] = 0xFF;
			opn6001W[26] = 0xFF;
			opn6001W[27] = 0xFF;	
		 /*
			* ret = SPII2CSetCmdValue(DRAG_8080_ISP_INIT_SET, (uint32_t *)&isp_init_param_,sizeof(isp_init_param_) / 4);
			* SPII2CSetCmdValue(uint32_t cmd, uint32_t *value, uint32_t num)
			* SPII2CMultipleRegWr(uint32_t addr, uint32_t *data, uint32_t len)
			* ret = i2c_device_->send_i2c_words(DRAG_I2C_ADDR, LITTLE_TO_BIG_ENDIAN(addr), tx_data,len + 1);
			*                                     
			*/
			statue |= i2cdevWrite(MASTER_I2C3_DEV, opn6002Address, 0x1C, opn6001W);
			vTaskDelay(10);
			
			/* ret = SPII2CCheckISPCmdStatus(cmd); */
			/* SPII2CRegRd(DRAG_STA_REG, &cmd_status); */
			/* ret = i2c_device_->read_i2c_words(DRAG_I2C_ADDR, LITTLE_TO_BIG_ENDIAN(addr), rx_data, 3); */
			/* default value cmd = 0x8080 */
			opn6001W[0] = 0x40;
			opn6001W[1] = 0x00;		
			opn6001W[2] = 0x30;		
			opn6001W[3] = 0x04;		
	    opn6001W[4] = 0xFF;		
	    opn6001W[5] = 0xFF;		
	    opn6001W[6] = 0xFF;	
	    opn6001W[7] = 0xFF;
			while(1)
			{
					statue |= i2cdevWrite(MASTER_I2C3_DEV, opn6002Address, sizeof(uint32_t) * 2,       opn6001W);
		     	statue |= i2cdevRead (MASTER_I2C3_DEV, opn6002Address, sizeof(uint32_t) * (3 + 2), opn6001R);
          vTaskDelay(10);
				  sumCheck = 0x00;				
          for(uint8_t j = 0x00; j < sizeof(uint32_t) * (3 + 2);j++)
				     sumCheck += opn6001R[j];
				  if(sumCheck == (0x12+0x34+0x12+0x34))
						break;	
			}

			/* default value cmd = 0x8080 */
			opn6001W[0] = 0x40;
			opn6001W[1] = 0x00;		
			opn6001W[2] = 0x30;		
			opn6001W[3] = 0x00;		
	    opn6001W[4] = 0xFF;		
	    opn6001W[5] = 0xFF;		
	    opn6001W[6] = 0xFF;	
	    opn6001W[7] = 0xFF;
			while(1)
			{
					statue |= i2cdevWrite(MASTER_I2C3_DEV, opn6002Address, sizeof(uint32_t) * 2,       opn6001W);
		     	statue |= i2cdevRead (MASTER_I2C3_DEV, opn6002Address, sizeof(uint32_t) * (3 + 2), opn6001R);
          vTaskDelay(10);
				  sumCheck = 0x00;				
          for(uint8_t j = 0x00; j < sizeof(uint32_t) * (3 + 2);j++)
				     sumCheck += opn6001R[j];
				  if(sumCheck == (0x12+0x34+0x12+0x34+0x80+0x80))
						break;	
			}			
  }
  
	if(DragSetISPStart)
	{

			/**********************************************************************************************/
			/* step 2  ret = SPII2CCheckISPCmdStatus(cmd); */
			/* ret = SPII2CCheckISPIsIDL(); SPII2CRegRd(DRAG_IDLE_REG, &status); DRAG_IDLE_REG = 0x40003004 */
			/* ret = i2c_device_->read_i2c_words(DRAG_I2C_ADDR, LITTLE_TO_BIG_ENDIAN(addr), rx_data, 3); */
		  /* default value IDEL_STATE == 0x12341234 */
			/* default value cmd = 0x8080 */
			opn6001W[0] = 0x40;
			opn6001W[1] = 0x00;		
			opn6001W[2] = 0x30;		
			opn6001W[3] = 0x04;		
	    opn6001W[4] = 0xFF;		
	    opn6001W[5] = 0xFF;		
	    opn6001W[6] = 0xFF;	
	    opn6001W[7] = 0xFF;
			while(1)
			{
					statue |= i2cdevWrite(MASTER_I2C3_DEV, opn6002Address, sizeof(uint32_t) * 2,       opn6001W);
		     	statue |= i2cdevRead (MASTER_I2C3_DEV, opn6002Address, sizeof(uint32_t) * (3 + 2), opn6001R);
          vTaskDelay(10);
				  sumCheck = 0x00;				
          for(uint8_t j = 0x00; j < sizeof(uint32_t) * (3 + 2);j++)
				     sumCheck += opn6001R[j];
				  if(sumCheck == (0x12+0x34+0x12+0x34))
						break;	
			}

			/* Set the value of the relevant parameter with the command  */
			pointer = (uint32_t *)&msg;		
			num = 1;
			
			msg.msg_head.size = sizeof(MsgHead) + sizeof(uint32_t) * num; // num last deal
			msg.msg_head.cmd = 0x8081;
			msg.msg_head.cam_id = 1;
			for(uint32_t i = 0; i < num; i++)
					msg.buffer[i] = true;	
			msg.msg_head.checksum = SPII2CGetCheckSum(&msg.msg_head);
			opn6001W[0] = 0x40;
			opn6001W[1] = 0x00;		
			opn6001W[2] = 0x70;		
			opn6001W[3] = 0x00;
			
			for(uint16_t i = 0x04; i < (0x18); i+=4) /* 0x18 = 24  test value */
			{
				opn6001W[i]   = (*pointer) >> 24;
				opn6001W[i+1] = (*pointer) >> 16;
				opn6001W[i+2] = (*pointer) >>  8;
				opn6001W[i+3] = (*pointer) >>  0;
				pointer++;
			}
			opn6001W[16] = 0xFF;
			opn6001W[17] = 0xFF;
			opn6001W[18] = 0xFF;
			opn6001W[19] = 0xFF;			
		 /*
			* ret = SPII2CSetCmdValue(DRAG_8080_ISP_INIT_SET, (uint32_t *)&isp_init_param_,sizeof(isp_init_param_) / 4);
			* SPII2CSetCmdValue(uint32_t cmd, uint32_t *value, uint32_t num)
			* SPII2CMultipleRegWr(uint32_t addr, uint32_t *data, uint32_t len)
			* ret = i2c_device_->send_i2c_words(DRAG_I2C_ADDR, LITTLE_TO_BIG_ENDIAN(addr), tx_data,len + 1);
			*                                     
			*/
			statue |= i2cdevWrite(MASTER_I2C3_DEV, opn6002Address, 0x14, opn6001W);
		  vTaskDelay(10);
			
			/* ret = SPII2CCheckISPCmdStatus(cmd); */
			/* SPII2CRegRd(DRAG_STA_REG, &cmd_status); */
			/* ret = i2c_device_->read_i2c_words(DRAG_I2C_ADDR, LITTLE_TO_BIG_ENDIAN(addr), rx_data, 3); */
			/* default value cmd = 0x8081 */
			/* default value cmd = 0x8080 */
			opn6001W[0] = 0x40;
			opn6001W[1] = 0x00;		
			opn6001W[2] = 0x30;		
			opn6001W[3] = 0x04;		
	    opn6001W[4] = 0xFF;		
	    opn6001W[5] = 0xFF;		
	    opn6001W[6] = 0xFF;	
	    opn6001W[7] = 0xFF;
			while(1)
			{
					statue |= i2cdevWrite(MASTER_I2C3_DEV, opn6002Address, sizeof(uint32_t) * 2,       opn6001W);
		     	statue |= i2cdevRead (MASTER_I2C3_DEV, opn6002Address, sizeof(uint32_t) * (3 + 2), opn6001R);
          vTaskDelay(10);
				  sumCheck = 0x00;				
          for(uint8_t j = 0x00; j < sizeof(uint32_t) * (3 + 2);j++)
				     sumCheck += opn6001R[j];
				  if(sumCheck == (0x12+0x34+0x12+0x34))
						break;	
			}			

			
			opn6001W[0] = 0x40;
			opn6001W[1] = 0x00;		
			opn6001W[2] = 0x30;		
			opn6001W[3] = 0x00;		
	    opn6001W[4] = 0xFF;		
	    opn6001W[5] = 0xFF;		
	    opn6001W[6] = 0xFF;	
	    opn6001W[7] = 0xFF;
			while(1)
			{
					statue |= i2cdevWrite(MASTER_I2C3_DEV, opn6002Address, sizeof(uint32_t) * 2,       opn6001W);
		     	statue |= i2cdevRead (MASTER_I2C3_DEV, opn6002Address, sizeof(uint32_t) * (3 + 2), opn6001R);
          vTaskDelay(10);
				  sumCheck = 0x00;				
          for(uint8_t j = 0x00; j < sizeof(uint32_t) * (3 + 2);j++)
				     sumCheck += opn6001R[j];
				  if(sumCheck == (0x12+0x34+0x12+0x34+0x80+0x81))
						break;	
			}		

		}
	
		flag = true;

}







