`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2023/09/25 15:39:11
// Design Name: 
// Module Name: BMI088_SPI_CTRL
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


module BMI088_SPI_CTRL(
    input clk,
    input rst_n,
    input clk_axi,
    input SDI,
    input enb,
    input [4:0] addrb,
    output [15:0] BMI088_OUTPUT,
    output SCLK,
    output CSB_ACCEL,
    output CSB_GYRO,
    output SDO

    );
    wire enb;
    wire [4:0] addrb;
    wire [15:0] BMI088_OUTPUT;
//    reg clk = 0;
//    always@(posedge clk_50m)
//      begin
//        clk <= ~clk;
//      end
    wire clk_axi;
//    wire rst_n;
    wire data_valid;
    reg spi_start;
    reg dir;
    wire SS;
    wire SS_write;
    wire SS_read;
    wire [15:0] data_send;
    wire [7:0] addr;
    wire done;
    wire [7:0] data_rec;
    reg [3:0] REG_write_number;
    reg [3:0] REG_read_number;
    wire [3:0] REG_write_size;
    wire [4:0] REG_read_size;
    reg state_w_r;
    reg [3:0] STATE;
    reg [21:0] softreset_cnt = 22'b0;  //101101110001101100000
    reg [7:0] write_20us_cnt;
    reg ACC_POSEDGE;
    reg [7:0] MSB;
    reg [7:0] LSB;
    reg [15:0] whole_SB;
//    wire CSB_ACCEL;
    reg [7:0] cnt_acc;
    reg wea;
    reg [15:0] BMI088_DATA;
    reg [4:0] addra;
//assign data = data_rec;
//    assign ACCEL = ACC_POSEDGE ? CSB_ACCEL : ACC_POSEDGE;
    assign SS = state_w_r ? SS_write : SS_read;

//读写控制信号生成
    always@(posedge clk or negedge rst_n)
      begin
       if(!rst_n)
         begin
           STATE <= 4'b0;
           softreset_cnt <= 21'b0;
           REG_write_number <= 4'b0;
           REG_read_number <= 4'b0;
           state_w_r <= 1'b0;
           dir <= 1'b0;
           write_20us_cnt <= 8'b0;
         end
       else
         begin
           case(STATE)
             0 : begin
                   state_w_r <= 1'b0;
                   dir <= 1'b1;
                   REG_read_number <= 4'b1000;
                   STATE <= 4'b01;
                 end
             1 : begin
                   spi_start <= 1'b1;
                   STATE <= 4'b10;
                 end
             2 : begin
                   spi_start <= 1'b0;
                   if(done)
                     begin
                       STATE <= 4'b11;
                       REG_read_number <= 4'b0;
                     end
                 end
             3 : begin
                   state_w_r <= 1'b1;
                   dir <= 1'b0;
                   write_20us_cnt <= write_20us_cnt + 1;
                   if(write_20us_cnt == 8'b11100110)
                     begin
                       STATE <= 4'b100;
                       write_20us_cnt <= 0;
                     end
                 end
             4 : begin
                   spi_start <= 1'b1;
                   STATE <= 4'b101;
                 end
             5 : begin
                   spi_start <= 1'b0;
                   if(done)
                     begin
                       if(REG_write_number == 1'b1 || REG_write_number == 2'b10)
                         STATE <= 4'b110;
                       else
                         STATE <= 4'b111;
                     end
                 end
             6 : begin
                   if(softreset_cnt == 22'b1001100010010110100100)
                     begin
                       STATE <= 4'b111;
                       softreset_cnt <= 0;
                     end
                   else
                     softreset_cnt <= softreset_cnt + 1'b1;
                 end
             7 : begin
                   REG_write_number <= REG_write_number + 1'b1;
                    if(REG_write_number == REG_write_size)
                       STATE <= 4'b1000;
                    else
                      STATE <= 4'b11;
                 end
             8 : begin
                   state_w_r <= 1'b0;
                   dir <= 1'b1;
                   write_20us_cnt <= write_20us_cnt + 1;
                   if(write_20us_cnt == 8'b11100110)
                     begin
                       STATE <= 4'b1001;
                       write_20us_cnt <= 0;
                     end
                 end
             9 : begin
                   spi_start <= 1'b1;
                   STATE <= 4'b1010;
                 end
             10 : begin
                   spi_start <= 1'b0;
                   if(done)
                     begin
                       STATE <= 4'b1011;
                       REG_read_number <= REG_read_number + 1'b1;
                     end
                   end
             11 : begin
                   STATE <= 4'b1000;
                   if(REG_read_number > REG_read_size)
                     REG_read_number <= 4'b0;
                   else
                     REG_read_number <= REG_read_number;
                 end
           endcase
         end
       end

    always@(posedge clk or negedge rst_n)
      begin
        if(!rst_n)
          begin
            whole_SB <= 16'b0;
            BMI088_DATA <= 16'b0;
            addra <= 5'b0;
            wea <= 1'b0;
          end
        else if(data_valid)
          begin
            if(REG_read_number[0]==0)
              begin
                wea <= 1'b0;
                if(REG_read_number==4'b0110)
                  BMI088_DATA[15:3] <= {5'b0, data_rec};
                else
                  BMI088_DATA[15:8] <= data_rec;
              end
            else if(REG_read_number[0]==1)
              begin
                wea <= 1'b1;
                addra <= (REG_read_number >> 1) * 4;
                if(REG_read_number==4'b0111)
                  BMI088_DATA[2:0] <= data_rec[7:5];
                else
                  BMI088_DATA[7:0] <= data_rec;
              end
          end
        else
          wea <= 1'b0;
      end

//assign clk_axi = clk;
//assign enb = 1;
//assign addrb = 4'b100;

BMI088_BRAM_CTRL bram_ctrl(
    .clk(clk),
    .clk_axi(clk_axi),
    .rst_n(rst_n),
    .BMI088_DATA(BMI088_DATA),
    .addra(addra),
    .addrb(addrb),
    .wea(wea),
    .enb(enb),
    .BMI088_OUTPUT(BMI088_OUTPUT)
    );
    
    
    SPI_interface BMI088_SPI(
    .clk(clk),
    .rst_n(rst_n),
    .spi_start(spi_start),    //发送传输开始信号
    .dir(dir),    //数据传输方向，0为输出，1为输入
    .SS(SS),    //片选信号，0为加速度计，1为陀螺仪
    .data_send(data_send),    //输出数据     输出数据包括1位输出信号，7位地址信号和8位数据
    .addr(addr),    //读取数据地址输入   读取地址包括1位输入信号和7位地址数据
    .data_rec(data_rec),    //接收数据
    .done(done),    //操作完毕
    .SDO(SDO),    //SPI串行输出
    .SCLK(SCLK),    //SPI时钟
    .CSB_ACCEL(CSB_ACCEL),    //加速度计片选
    .CSB_GYRO(CSB_GYRO),    //陀螺仪片选
    .data_valid(data_valid),
    .SDI(SDI)    //SPI串行输入
    );
    
    write_reg BMI088_write(
    .REG_write_number(REG_write_number),
    .SS_write(SS_write),
    .REG_data(data_send),    //{1bit W/R + 7bit addr + 8bit data}  MSB First
    .REG_write_size(REG_write_size)
    );
    
    read_reg BMI088_read(
    .REG_read_number(REG_read_number),
    .SS_read(SS_read),
    .REG_addr(addr),    //{1bit W/R + 7bit addr }  MSB First
    .REG_read_size(REG_read_size)
    );
    
//    ila_0 BMI088ila (
//	.clk(clk), // input wire clk
//	.probe0(SCLK), // input wire [0:0]  probe0  
//	.probe1(SDO), // input wire [0:0]  probe1 
//	.probe2(SDI), // input wire [0:0]  probe2 
//	.probe3(CSB_ACCEL), // input wire [0:0]  probe3 
//	.probe4(CSB_GYRO), // input wire [0:0]  probe4 
//	.probe5(REG_read_number), // input wire [0:0]  probe5 
//	.probe6(data_valid), // input wire [0:0]  probe6 
//	.probe7(wea), // input wire [0:0]  probe7
//	.probe8(data_rec), // input wire [0:0]  probe7
//	.probe9(addra), // input wire [3:0]  probe9 
//	.probe10(BMI088_DATA), // input wire [15:0]  probe10
//	.probe11(addrb), // input wire [3:0]  probe9 
//	.probe12(BMI088_OUTPUT) // input wire [15:0]  probe10
//);
    
//    self_rst rrst(
//    .clk(clk),
////    .self_rst_cnt(self_rst_cnt),
//    .rst_n(rst_n)
//    );
    
    
endmodule
