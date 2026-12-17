`timescale 1ns / 1ps
//                     Author: Md Ahad Ali
module mux_b (
    input  wire [63:0] rs2_data,   // from Register File
    input  wire [63:0] imm,        // from Immediate Generator
    input  wire [1:0]  b_sel,      // from Instruction Decoder
    output reg  [63:0] alu_b       // to alu64 input "b"
);

    localparam [1:0] B_RS2  = 2'b00,
                     B_IMM  = 2'b01,
                     B_FOUR = 2'b10;

    always @(*) begin
        case (b_sel)
            B_RS2   : alu_b = rs2_data;
            B_IMM   : alu_b = imm;
            B_FOUR  : alu_b = 64'd4;
            default : alu_b = 64'b0;
        endcase
    end

endmodule
