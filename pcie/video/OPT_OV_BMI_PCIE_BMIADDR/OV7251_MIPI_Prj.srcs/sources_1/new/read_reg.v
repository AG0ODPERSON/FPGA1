`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2023/09/26 16:19:45
// Design Name: 
// Module Name: read_reg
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


module read_reg(
    input [3:0] REG_read_number,
    output SS_read,
    output [7:0] REG_addr,    //{1bit W/R + 7bit addr }  MSB First
    output [4:0] REG_read_size
    );
    reg [8:0] SS_REG;
    assign SS_read = SS_REG[8];
    assign REG_addr = SS_REG[7:0];
    assign REG_read_size = 5'd13;
    
    always@(*)
      begin
        case(REG_read_number)    //SS_W/R_ADDR
          0 : SS_REG <= 9'b0_1_001_0011;    //ACC_X_MSB
          1 : SS_REG <= 9'b0_1_001_0010;    //ACC_X_LSB
          2 : SS_REG <= 9'b0_1_001_0101;    //ACC_Y_MSB
          3 : SS_REG <= 9'b0_1_001_0100;    //ACC_Y_LSB
          4 : SS_REG <= 9'b0_1_001_0111;    //ACC_Z_MSB
          5 : SS_REG <= 9'b0_1_001_0110;    //ACC_Z_LSB
          6 : SS_REG <= 9'b0_1_010_0010;    //TEMP_MSB
          7 : SS_REG <= 9'b0_1_010_0011;    //TEMP_LSB
//          8 : SS_REG <= 9'b0_1_000_0000;    //ACC ID
//          8 : SS_REG <= 9'b0_1_111_1100;    //ACC ID
          
//          9 : SS_REG <= 9'b1_1_000_0011;    //RATE_X_MSB
//          10 : SS_REG <= 9'b1_1_000_0010;    //RATE_X_LSB
//          11 : SS_REG <= 9'b1_1_000_0101;    //RATE_Y_MSB
//          12 : SS_REG <= 9'b1_1_000_0100;    //RATE_Y_LSB
//          13 : SS_REG <= 9'b1_1_000_0111;    //RATE_Z_MSB
//          14 : SS_REG <= 9'b1_1_000_0110;    //RATE_Z_LSB
//          15 : SS_REG <= 9'b1_1_000_0000;    //GYRO_ID
//          15 : SS_REG <= 9'b1_1_000_1111;    //RATE_Z_LSB

          8 : SS_REG <= 9'b1_1_000_0011;    //RATE_X_MSB
          9 : SS_REG <= 9'b1_1_000_0010;    //RATE_X_LSB
          10 : SS_REG <= 9'b1_1_000_0101;    //RATE_Y_MSB
          11 : SS_REG <= 9'b1_1_000_0100;    //RATE_Y_LSB
          12 : SS_REG <= 9'b1_1_000_0111;    //RATE_Z_MSB
          13 : SS_REG <= 9'b1_1_000_0110;    //RATE_Z_LSB

          default : SS_REG <= 9'b0;
        endcase
      end
    
endmodule
