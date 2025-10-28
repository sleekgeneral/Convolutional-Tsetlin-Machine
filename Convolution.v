`timescale 1ns / 1ps

module Convolution (
    input clk,
    input rst,
    input conv_enable,
    input pe_enable,
    input [6:0] pixels,
    input [2:0] patch_size,
    input [48:0] rule,
    input [48:0] neg_rule,
    input Xmatch,
    input Ymatch,
    output reg clause_op
);

reg [6:0] conv_unit[0:6];
reg [6:0] out_3, out_5, out_7;
reg [6:0] neg_out_3, neg_out_5, neg_out_7;
reg row_3, row_5, row_7;
reg neg_row_3, neg_row_5, neg_row_7;
reg out [0:48];
reg neg_out [0:48];
integer i,j;
always @(posedge clk or posedge rst) begin
    if (rst) begin
        for (i = 0; i < 49; i = i + 1)
            conv_unit[i] <= 7'b0;
    end else if (pe_enable) begin
        for ( i = 0 ; i < patch_size ; i = i + 1)
            begin
                conv_unit [i] [0] <=  pixels[i];
                for(j = 1 ; j < patch_size ; j = j + 1) 
                begin
                    conv_unit[ i ] [j] <= conv_unit[ i ][ j - 1 ];
                end
            end
            end
end

// Compare and reduce
always @(*) begin
    for (i = 0; i < 49; i = i + 1) begin
        out[i]     = conv_unit[i/7][i%7] ~^ rule[i];
        neg_out[i] = (~conv_unit[i/7][i%7]) ~^ neg_rule[i];
    end

    out_3 = 7'b0;
    out_5 = 7'b0;
    out_7 = 7'b0;
    neg_out_3 = 7'b0;
    neg_out_5 = 7'b0;
    neg_out_7 = 7'b0;

    for (i = 0; i < patch_size; i = i + 1) begin
        if (patch_size >= 3) begin
            out_3[i]     = out[i * 7 + 0] & out[i * 7 + 1] & out[i * 7 + 2];
            neg_out_3[i] = neg_out[i * 7 + 0] & neg_out[i * 7 + 1] & neg_out[i * 7 + 2];
        end
        if (patch_size >= 5) begin
            out_5[i]     = out_3[i] & out[i * 7 + 3] & out[i * 7 + 4];
            neg_out_5[i] = neg_out_3[i] & neg_out[i * 7 + 3] & neg_out[i * 7 + 4];
        end
        if (patch_size == 7) begin
            out_7[i]     = out_5[i] & out[i * 7 + 5] & out[i * 7 + 6];
            neg_out_7[i] = neg_out_5[i] & neg_out[i * 7 + 5] & neg_out[i * 7 + 6];
        end
    end

    row_3 = &out_3[2:0];
    row_5 = &out_5[4:0];
    row_7 = &out_7[6:0];

    neg_row_3 = &neg_out_3[2:0];
    neg_row_5 = &neg_out_5[4:0];
    neg_row_7 = &neg_out_7[6:0];
end

always @(posedge clk or posedge rst) begin
    if (rst) begin
        clause_op <= 0;
    end else begin
        case (patch_size)
            3: clause_op <= Ymatch & Xmatch & row_3 & neg_row_3;
            5: clause_op <= Ymatch & Xmatch & row_5 & neg_row_5;
            7: clause_op <= Ymatch & Xmatch & row_7 & neg_row_7;
            default: clause_op <= 0;
        endcase
    end
end

endmodule