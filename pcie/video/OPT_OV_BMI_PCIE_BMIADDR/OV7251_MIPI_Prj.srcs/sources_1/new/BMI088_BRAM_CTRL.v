`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2023/11/17 16:43:56
// Design Name: 
// Module Name: BMI088_BRAM_CTRL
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


module BMI088_BRAM_CTRL(
    input clk,
    input clk_axi,
    input rst_n,
    input [15:0] BMI088_DATA,
    input [3:0] addra,
    input [3:0] addrb,
    input wea,
    input enb,
    output [15:0] BMI088_OUTPUT
    );
    

//    wire data_i_a;
//    wire data_o_b;
    
    BRAM#(
    .DATA_WIDTH(16)
    )
    bram1(
    .clk(clk),
    .clk_axi(clk_axi),
    .wea(wea),                  //enable write signal of channel a
    .enb(enb),                  //enable signal of channel b
    .addra(addra),          //address of channel a
    .addrb(addrb),          //address of channle b
    .data_i_a(BMI088_DATA),      //data input of channel a
    .data_o_b(BMI088_OUTPUT) //data output of channel b
);
    
    
endmodule
