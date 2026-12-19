`timescale 1ns / 1ps
module wb_mux (
    input  wire [63:0] alu_result,
    input  wire [63:0] mem_data,
    input  wire [63:0] pc_plus4,
    input  wire [1:0]  wb_sel,
    output reg  [63:0] wb_data
);

    always @(*) begin
        case (wb_sel)
            2'b00:   wb_data = alu_result;
            2'b01:   wb_data = mem_data;
            2'b10:   wb_data = pc_plus4;
            default: wb_data = 64'd0;
        endcase
    end

endmodule
