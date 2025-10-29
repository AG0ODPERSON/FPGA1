`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2023/11/14 20:27:17
// Design Name: 
// Module Name: BRAM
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


module BRAM#(
parameter DATA_WIDTH = 6'd16
)
(
    input clk,
    input clk_axi,

    input wea,                  //enable write signal of channel a
    input enb,                  //enable signal of channel b

    input [3:0] addra,          //address of channel a
    input [3:0] addrb,          //address of channle b

    input [DATA_WIDTH:0] data_i_a,      //data input of channel a
    output reg [DATA_WIDTH:0] data_o_b //data output of channel b
);
(* ram_style = "block" *)reg [DATA_WIDTH:0] RAM [127:0];         //DATAWIDTH = 16, DEPTH = 256 = 2^8


always @(posedge clk) begin     //write channel
    if(wea) begin
        RAM[addra] <= data_i_a;
    end
end

always @(posedge clk_axi) begin    //read channel
    if(enb) begin
        data_o_b <= RAM[addrb];
    end
end
endmodule
