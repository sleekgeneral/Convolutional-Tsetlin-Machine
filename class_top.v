`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11.07.2025 18:30:22
// Design Name: 
// Module Name: class_top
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

module class_top#(
    parameter CLAUSEN = 4,
    CLASSN = 3,
    DMA_WIDTH = 8,
    HEIGHT = 32,
    WIDTH = 32,
    CLAUSE_WIDTH = (35 + HEIGHT + WIDTH)*2,
    MAX_LOOP = HEIGHT * WIDTH / DMA_WIDTH
)(  
    input clk,
    input rst,
    input [$clog2(WIDTH):0]width,
    input [$clog2(HEIGHT):0]height,
    input [$clog2(CLASSN):0]classes,
    input [$clog2(CLAUSEN):0]clauses,
    input [2:0] patch_size,
    input [2:0] stride,
    input wea,
    input [$clog2(CLAUSEN*CLASSN):0]bram_addr_a,
    input [7:0] dma_data,
    input [CLAUSE_WIDTH - 1:0]clause_write,
    output reg tready,
    output reg [3:0] class_op
);
    wire [9:0] class_sum [0:CLASSN-1];
    integer i = 0,j,k,l;
    reg [9:0] max_sum;
    wire done;
    genvar idx;
    reg reset_seen = 0;
    wire clause_act; 
    reg [5:0] cycle_count;
    reg shift_enable;
    wire [7:0] pixel_out;
    wire [7:2] residues_buf;
    wire [7:2] residues_rmu;
    wire [$clog2(WIDTH) :0] img_width_count;
    wire [7:0] pe_en;   
    wire reset;
    assign reset = wea || rst;
    wire[6:0] processor_in1,processor_in2,processor_in3,processor_in4,processor_in5,processor_in6,processor_in7,processor_in8;
    wire [WIDTH - 1:0] p1x1;
    wire [HEIGHT - 1:0] p1y1,p2y1,p3y1,p4y1,p5y1,p6y1,p7y1,p8y1;
    genvar b; 
    wire cycle_change;
    
    generate
    for (b = 2; b < 8; b = b + 1) begin: reverse_loop 
    assign residues_rmu [b] = residues_buf[9 - b];
    end 
    endgenerate
    
    buffer #(.BUF_WIDTH(WIDTH+2)) Buf(
        .clk(clk),
        .rst(reset),
        .pixel_in(dma_data),
        .shift_enable(shift_enable),
        .done(1'b0),
        .img_width(width),
        .pixel_out(pixel_out),
        .residues(residues_buf),
        .cycle_change(cycle_change),
        .img_width_count(img_width_count)
    );
    
     remapunit #(
                .IMG_WIDTH(WIDTH), 
                .IMG_HEIGHT(HEIGHT) 
                ) R (
        .clk(clk),
        .rst(reset),
        .patch_size(patch_size),
        .stride(stride),
        .done(done),
        .img_width(width),
        .img_height(height),
        .xcor1(img_width_count),
        .pixel_in(pixel_out),
        .residues(residues_rmu),
        .cycle_counts(cycle_count),
        .cycle_detect(cycle_change),
        .processor_in1(processor_in1), .processor_in2(processor_in2),
        .processor_in3(processor_in3), .processor_in4(processor_in4),
        .processor_in5(processor_in5), .processor_in6(processor_in6),
        .processor_in7(processor_in7), .processor_in8(processor_in8),
        .p_en(pe_en),
        .p1y1(p1y1), .p1x1(p1x1), .p2y1(p2y1),.p3y1(p3y1), .p4y1(p4y1), 
        .p5y1(p5y1), .p6y1(p6y1),.p7y1(p7y1), .p8y1(p8y1),
        .clause_act(clause_act)
    );
    always @(posedge clk) begin
    tready = !(wea || rst);
        if(reset)begin
            if (!reset_seen) begin
            cycle_count <= 1;
            k <= -1;
            reset_seen <= 1;
            end
        shift_enable <= 1'b0;
        end
        
        else shift_enable <=1'b1; 
        if(cycle_change && reset_seen)cycle_count <= cycle_count + 1;
    end
    
    generate
        for(idx = 0; idx < CLASSN; idx = idx + 1) begin : top_gen
            top #(
                .WIDTH(WIDTH), 
                .HEIGHT(HEIGHT), 
                .CLAUSEN(CLAUSEN),
                .CLASSN(CLASSN),
                .CLAUSE_WIDTH(CLAUSE_WIDTH)
                ) T (
            .clk(clk),
            .rst(rst || idx >= classes),
            .patch_size(patch_size),
            .stride(stride),
            .wea(wea),
            .bram_addr_a(bram_addr_a),
            .clause_write(clause_write),
            .pe_en(pe_en),
            .clauses(clauses),
            .class_no(idx),
            .clause_act(clause_act),
            .processor_in1(processor_in1),
            .processor_in2(processor_in2),
            .processor_in3(processor_in3),
            .processor_in4(processor_in4),
            .processor_in5(processor_in5),
            .processor_in6(processor_in6),
            .processor_in7(processor_in7),
            .processor_in8(processor_in8),
            .p1y1(p1y1),
            .p1x1(p1x1),
            .p2y1(p2y1),
            .p3y1(p3y1),
            .p4y1(p4y1),
            .p5y1(p5y1),
            .p6y1(p6y1),
            .p7y1(p7y1),
            .p8y1(p8y1),
            .class_sum(class_sum[idx]),
            .done(done)
            );

        end
    endgenerate
always @(posedge clk or posedge rst) begin
    if (rst) begin
        max_sum <= 0;
        class_op <= 0;
    end else begin
        if (done) begin
            for (k = 1; k <= classes; k = k + 1) begin
                if ($signed(class_sum[k]) >= $signed(max_sum)) begin
                    max_sum <= class_sum[k];
                    class_op <= k[3:0];
                end
            end
        end
    end
end


endmodule