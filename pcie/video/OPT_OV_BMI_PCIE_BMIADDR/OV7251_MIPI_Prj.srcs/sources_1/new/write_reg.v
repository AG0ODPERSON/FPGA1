`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2023/09/26 14:34:20
// Design Name: 
// Module Name: wirte_reg
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module write_reg(
    input [3:0] REG_write_number,
    output SS_write,
    output [15:0] REG_data,    //{1bit W/R + 7bit addr + 8bit data}  MSB First
    output [3:0] REG_write_size
    );
    reg [16:0] SS_REG;    //{1bit SS + 16bit data}
    assign SS_write = SS_REG[16];
    assign REG_data = SS_REG[15:0];
    assign REG_write_size = 4'd8;
    
    always@(*)
      begin
        case(REG_write_number)    //SS_W/R_ADDR_DATA
//          0 : SS_REG <= 17'b0_0_111_1110_1011_0110;    //ACC_SOFTRESET 7E  B6 初始化寄存器 1ms后重启
//          1 : SS_REG <= 17'b1_0_001_0100_1011_0110;    //GYRO_SOFTRESET 14  B6 30ms后重置
//          2 : SS_REG <= 17'b0_0_111_1100_0000_0000;    //ACC_PWR_CONF 7C  03挂起  00主动  初始位挂起，切换为主动 50ms
          
          
//          3 : SS_REG <= 17'b0_0_111_1101_0000_0100;    //ACC_PWR_CTRL 7D  00关闭  04打开  每次初始化寄存器后打开
          0 : SS_REG <= 17'b0_0_111_1100_0000_0000;    //ACC上电
          1 : SS_REG <= 17'b1_0_001_0100_1011_0110;     //GYRO初始化
          2 : SS_REG <= 17'b0_0_111_1101_0000_0100;    //CTRL打开 等50ms
          3 : SS_REG <= 17'b0_0_100_0001_0000_0000;
          
          4 : SS_REG <= 17'b0_0_100_0001_0000_0000;    //ACC_RANGE 41  00+-3g 01+-6g 02+-12g 03+-24g 测量范围
          5 : SS_REG <= 17'b0_0_100_0000_1010_1100;    //ACC_CONF 40  {1 reserved + 02 正常带宽 + 0C 1600Hz}
          6 : SS_REG <= 17'b1_0_001_0001_0000_0000;    //GYRO_LPM1 11  00 开启陀螺仪，正常供电
          7 : SS_REG <= 17'b1_0_001_0000_0000_0000;    //GYRO_BANDWIDTH 10  00 写入带宽2000Hz 532Hz滤波器带宽
          8 : SS_REG <= 17'b1_0_000_1111_0000_0010;    //GYRO_RANGE 0F  00 测量范围+-500
          
          
//          4 : SS_REG <= 17'b0_0_111_1101_0000_0100;    //ACC_RANGE 41  00+-3g 01+-6g 02+-12g 03+-24g 测量范围
//          5 : SS_REG <= 17'b0_0_111_1101_0000_0100;    //ACC_CONF 40  {1 reserved + 02 正常带宽 + 0C 1600Hz}
//          6 : SS_REG <= 17'b0_0_111_1101_0000_0100;    //GYRO_LPM1 11  00 开启陀螺仪，正常供电
//          7 : SS_REG <= 17'b0_0_111_1100_0000_0000;    //GYRO_BANDWIDTH 10  00 写入带宽2000Hz 532Hz滤波器带宽
//          8 : SS_REG <= 17'b0_0_111_1100_0000_0000;    //GYRO_RANGE 0F  00 测量范围+-500
          default : SS_REG <= 17'b0;
        endcase
      end

endmodule
