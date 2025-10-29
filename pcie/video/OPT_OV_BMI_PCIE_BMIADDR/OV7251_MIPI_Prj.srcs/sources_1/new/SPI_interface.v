`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: SUNSHAN
// 
// Create Date: 2023/09/18 16:50:15
// Design Name: 
// Module Name: SPI_interface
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


module SPI_interface(
    input clk,
    input rst_n,
//用户接口
    input spi_start,    //发送传输开始信号
    input dir,    //数据传输方向，0为输出，1为输入
    input SS,    //片选信号，0为加速度计，1为陀螺仪
    input [15:0] data_send,    //输出数据     输出数据包括1位输出信号，7位地址信号和8位数据
    input [7:0] addr,    //读取数据地址输入   读取地址包括1位输入信号和7位地址数据
    output reg [7:0] data_rec,    //接收数据
    output reg done,    //操作完毕
//SPI物理接口
    input SDI,    //SPI串行读取
    output reg SCLK,    //SPI时钟
    output reg CSB_ACCEL,    //加速度计片选
    output reg CSB_GYRO,    //陀螺仪片选
    output reg data_valid,
    output reg SDO    //SPI串行输出
    );
    reg [2:0] cnt;    //8分频计数
    reg spi_trans_end;    //传输结束信号
    reg spi_trans_end_req;    //传输结束请求信号
    reg [4:0] bit_cnt_send_accel;    //加速度计发送计数器
    reg [4:0] bit_cnt_send_gyro;    //陀螺仪发送计数器
    reg [4:0] bit_cnt_rec_accel;    //加速度计接收计数器
    reg [4:0] bit_cnt_rec_gyro;    //陀螺仪接收计数器
    reg [23:0] data_rec_accel;    //加速度计接收数据
    reg [15:0] data_rec_gyro;    //陀螺仪接收数据
    wire [1:0] select;
    assign select = {dir,SS};
//8分频计数
    always@(posedge clk or negedge rst_n)
      begin
        if(!rst_n)
          cnt <= 3'b0;
        else if(!CSB_ACCEL || !CSB_GYRO)
          cnt <= cnt + 1'b1;
        else if(CSB_ACCEL && CSB_GYRO)
          cnt <= 3'b0;
        else
          cnt <= cnt;
      end
      
//SPI八分频时钟
    always@(posedge clk or negedge rst_n)
      begin
        if(!rst_n)
          SCLK <= 1'b0;
        else if(CSB_ACCEL && CSB_GYRO)
          SCLK <= 1'b0;
        else if(cnt[1:0] == 2'b11 && !spi_trans_end_req)
          SCLK <= ~SCLK;
        else 
          SCLK <= SCLK;
      end

//生成片选信号
    always@(posedge clk or negedge rst_n)
      begin
        if(!rst_n)
          begin
            CSB_ACCEL <= 1'b1;
            CSB_GYRO <= 1'b1;
          end
        else if(spi_start && !SS)
          CSB_ACCEL <= 1'b0;
        else if(spi_start && SS)
          CSB_GYRO <= 1'b0;
        else if(cnt == 3'b111 && spi_trans_end_req)
          begin
            CSB_ACCEL <= 1'b1;
            CSB_GYRO <= 1'b1;
          end
        else
          begin
            CSB_ACCEL <= CSB_ACCEL;
            CSB_GYRO <= CSB_GYRO;
          end
      end

//生成传输结束信号
    always@(posedge clk or negedge rst_n)
      begin
        if(!rst_n)
          spi_trans_end <= 1'b0;
        else if(CSB_ACCEL && CSB_GYRO)
          spi_trans_end <= 1'b0;
        else if(bit_cnt_send_accel == 5'b10000 || bit_cnt_send_gyro == 5'b10000 || bit_cnt_rec_gyro == 5'b10000 || bit_cnt_rec_accel == 5'b11000)
          spi_trans_end <= 1'b1;
        else 
          spi_trans_end <= spi_trans_end;
      end

//生成传输结束请求信号  该信号是为了控制使片选信号和SCLK信号满足时序关系，SCLK的结束到片选信号拉高之间有1个SCLK周期的间隔
    always@(posedge clk or negedge rst_n)
      begin
        if(!rst_n)
          spi_trans_end_req <= 1'b0;
        else if(cnt == 3'b111)
          spi_trans_end_req <= spi_trans_end; 
        else if(CSB_ACCEL && CSB_GYRO)
          spi_trans_end_req <= 1'b0;
        else
          spi_trans_end_req <= spi_trans_end_req;
      end

//加速度计发送计数器
    always@(posedge clk or negedge rst_n)
      begin
        if(!rst_n)
          bit_cnt_send_accel <= 5'b0;
        else if(CSB_ACCEL)
          bit_cnt_send_accel <= 5'b0;
        else if(cnt == 3'b011 && !CSB_ACCEL && !dir)    //dir=0,输出数据
          begin
            if(bit_cnt_send_accel == 5'b10000)
              bit_cnt_send_accel <= bit_cnt_send_accel;
            else
              bit_cnt_send_accel <= bit_cnt_send_accel + 1'b1;
          end
      end

 //SDO发送数据
     always@(posedge clk or negedge rst_n)
       begin
         if(!rst_n)
           SDO <= 1'b0;
         else if(!CSB_GYRO || !CSB_ACCEL)
           begin
             case(select)
               2'b00 :                                                                      //加速度计输出 
               begin
                 if(cnt == 3'b0 && !CSB_ACCEL)
                   begin
                     if(bit_cnt_send_accel != 5'b10000)
                       SDO <= data_send[15 - bit_cnt_send_accel];
                     else
                       SDO <= 1'b0;
                   end
                 else
                   SDO <= SDO;
               end
               2'b01 :                                                                      //陀螺仪输出
               begin
                 if(cnt == 3'b0 && !CSB_GYRO)
                   begin
                     if(bit_cnt_send_gyro != 5'b10000)
                       SDO <= data_send[15 - bit_cnt_send_gyro];
                     else
                       SDO <= 1'b0;
                   end
                 else
                   SDO <= SDO;
               end
               2'b10 :                                                                      //加速度计接收
               begin
                 if(cnt == 3'b0 && !CSB_ACCEL && bit_cnt_rec_accel <= 5'b00111)
                   SDO <= addr[7 - bit_cnt_rec_accel];
                 else if(cnt == 3'b111 && !CSB_ACCEL && bit_cnt_rec_accel > 5'b00111)
                   SDO <= 1'b0;
               end
               2'b11 :                                                                      //陀螺仪接收
               begin
                 if(cnt == 3'b0 && !CSB_GYRO && bit_cnt_rec_gyro <= 5'b00111)
                   SDO <= addr[7 - bit_cnt_rec_gyro];
                 else if(cnt == 3'b111 && !CSB_GYRO && bit_cnt_rec_gyro > 5'b00111)
                   SDO <= 1'b0;
               end
               default : SDO <= 1'b0;
             endcase
           end
         else if(CSB_GYRO && CSB_ACCEL)
           SDO <= 1'b0;
         else 
           SDO <= SDI;
       end
     
 //SDI接收数据
     always@(posedge clk or negedge rst_n)
       begin
         if(!rst_n)
           begin
             data_rec_accel <= 24'b0;
             data_rec_gyro <= 16'b0;
             data_rec <= 8'b0;
             data_valid <= 1'b0;
           end
         else if(CSB_GYRO && CSB_ACCEL)
           begin
             data_rec_accel <= 24'b0;
             data_rec_gyro <= 16'b0;
             data_rec <= 8'b0;
             data_valid <= 1'b0;
           end
         else if(select == 2'b10 && !CSB_ACCEL)
           begin
             if(bit_cnt_rec_accel == 5'd24)
               begin
                 data_rec <= data_rec_accel[7:0];
                 data_valid <= 1'b1;
               end
             else if(cnt == 2'b011)
               data_rec_accel[23 - bit_cnt_rec_accel] <= SDI;
             else
               data_rec_accel <= data_rec_accel;
           end
         else if(select == 2'b11 && !CSB_GYRO)
           begin
             if(bit_cnt_rec_gyro == 5'd16)
               begin
                 data_rec <= data_rec_gyro[7:0];
                 data_valid <= 1'b1;
               end
             else if(cnt == 2'b011)
               data_rec_gyro[15 - bit_cnt_rec_gyro] <= SDI;
             else
               data_rec_gyro <= data_rec_gyro;
           end
         else
           begin
             data_rec_accel <= data_rec_accel;
             data_rec_gyro <= data_rec_gyro;
             data_rec <= data_rec;
             data_valid <= data_valid;
           end
       end
     
//陀螺仪发送计数器
    always@(posedge clk or negedge rst_n)
      begin
        if(!rst_n)
          bit_cnt_send_gyro <= 5'b0;
        else if(CSB_GYRO)
          bit_cnt_send_gyro <= 5'b0;
        else if(cnt == 3'b011 && !CSB_GYRO && !dir)    //dir=0,输出数据
          begin
            if(bit_cnt_send_gyro == 5'b10000)
              bit_cnt_send_gyro <= bit_cnt_send_gyro;
            else
              bit_cnt_send_gyro <= bit_cnt_send_gyro + 1'b1;
          end
      end
      
//加速度计接收计数器
    always@(posedge clk or negedge rst_n)
      begin
        if(!rst_n)
          bit_cnt_rec_accel <= 5'b0;
        else if(CSB_ACCEL)
          bit_cnt_rec_accel <= 5'b0;
        else if(cnt == 3'b011 && !CSB_ACCEL && dir)    //dir=1,接收数据
          begin
            if(bit_cnt_rec_accel == 5'b11000)
              bit_cnt_rec_accel <= bit_cnt_rec_accel;
            else
              bit_cnt_rec_accel <= bit_cnt_rec_accel + 1'b1;
          end
      end
      
//陀螺仪接收计数器
    always@(posedge clk or negedge rst_n)
      begin
        if(!rst_n)
          bit_cnt_rec_gyro <= 5'b0;
        else if(CSB_GYRO)
          bit_cnt_rec_gyro <= 5'b0;
        else if(cnt == 3'b011 && !CSB_GYRO && dir)    //dir=1,接收数据
          begin
            if(bit_cnt_rec_gyro == 5'b10000)
              bit_cnt_rec_gyro <= bit_cnt_rec_gyro;
            else
              bit_cnt_rec_gyro <= bit_cnt_rec_gyro + 1'b1;
          end
      end
      
//操作完毕信号
    always@(posedge clk or negedge rst_n)
      begin
        if(!rst_n)
          done <= 1'b0;
        else if(spi_trans_end_req && cnt == 3'b111)
          done <= 1'b1;
        else if(CSB_GYRO && CSB_ACCEL)
          done <= 1'b0;
        else
          done <= done;
      end
      
      
endmodule
