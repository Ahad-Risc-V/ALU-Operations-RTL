`timescale 1ns / 1ps   
//                   Author: Md Ahad Ali

module mux_a (
    input  wire [63:0] rs1_data,
    input  wire [63:0] pc,
    input  wire [1:0]  a_sel,
    output reg  [63:0] alu_a
);

    localparam [1:0] A_RS1  = 2'b00,
                     A_PC   = 2'b01,
                     A_ZERO = 2'b10;

    always @(*) begin
        case (a_sel)
            A_RS1   : alu_a = rs1_data;
            A_PC    : alu_a = pc;
            A_ZERO  : alu_a = 64'b0;
            default : alu_a = 64'b0;
        endcase
    end

endmodule
