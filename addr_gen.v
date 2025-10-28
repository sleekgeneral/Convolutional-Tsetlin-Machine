`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.06.2025 20:46:55
// Design Name: 
// Module Name: addr_gen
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

module addr_gen#(
parameter  WIDTH = 32,
parameter  HEIGHT = 32			
)(
    input clk,
    input rst,
    input [5:0] cycle_counts,
    input [2:0] stride,
    input [2:0] patch_size,
    input [2:0] k,
    input [$clog2(WIDTH):0] xcor1,
    input [$clog2(WIDTH):0] image_width,
    input [$clog2(HEIGHT):0] image_height,
    input en,
    output reg clause_active,
    output reg [HEIGHT - 1:0] y1,
    output reg [WIDTH - 1:0] x1,
    output reg done
);

integer i;
reg [8:0] ycor1;
reg [5:0] cycle_count;
reg ena;
    always @(posedge clk) begin
    ena <= en;
    if(rst) begin
    ycor1 <= 0;
    clause_active <= 0;
    end
    else if(ena) begin
        clause_active <= 1'b1;
        if (patch_size == 3 && (stride == 1 || stride == 2)) begin
            if(cycle_count == 0)
                ycor1 <= stride * k;
            else if((k > 5 && stride == 1) || (k == 3 && stride == 2))
                ycor1 <= (cycle_count - 1) * 8 + stride * k;
            else
                ycor1 <= cycle_count * 8 + stride * k;
        end
       
        else if (patch_size == 3 && stride == 3) begin
            ycor1 <= k * 3 + (cycle_count / 3) * 24;
        end

        else if (patch_size == 5 && (stride == 1 || stride == 2 || stride == 4)) begin
            if(cycle_count == 0)
                ycor1 <= stride * k;
            else if((k > 3 && stride == 1) || (k > 1 && stride == 2) || (k == 1 && stride == 4))
                ycor1 <= (cycle_count - 1) * 8 + stride * k;
            else
                ycor1 <= cycle_count * 8 + stride * k;
        end

        else if (patch_size == 5 && stride == 3) begin
            ycor1 <= k * 3 + ((((cycle_count - 1) * (cycle_count > 1)) / 3) + ((k == 0 || k == 1) && cycle_count > 0)) * 24;
        end

        else if (patch_size == 5 && stride == 5) begin
            ycor1 <= k * 5 + (cycle_count / 5) * 40;
        end

        else if (patch_size == 7 && (stride == 1 || stride == 2 || stride == 4)) begin
            if(cycle_count == 0)
                ycor1 <= stride * k;
            else if((k > 1 && stride == 1) || (k > 0 && stride == 2) || (k == 1 && stride == 4))
                ycor1 <= (cycle_count - 1) * 8 + stride * k;
            else
                ycor1 <= cycle_count * 8 + stride * k;
        end

        else if (patch_size == 7 && stride == 3) begin
            ycor1 <= k * 3 + ((((cycle_count - 1) * (cycle_count > 1)) / 3) + ((k == 0) && cycle_count > 0)) * 24;
        end

        else if (patch_size == 7 && stride == 5) begin
            ycor1 <= k * 5 + ((((cycle_count - 1) * (cycle_count > 1)) / 5) + ((k == 0) && cycle_count > 0)) * 40;
        end
        else if (stride == 6) begin
            ycor1 <= k * 6 + ((((cycle_count - 1) * (cycle_count > 1)) / 3) + ((k == 0) && cycle_count > 0)) * 24;
        end

        else if (stride == 7) begin
            ycor1 <= k * 7 + (cycle_count / 7) * 56;
        end
    end
    else begin
    ycor1 <= 8'bx;
    clause_active <= 0;
    end
    end
    always @(*) begin
    if (ycor1 != 0) begin
        for (i = 0; i < HEIGHT; i = i + 1) begin
            if (i < ycor1)
                y1[i] = 1'b0;
            else
                y1[i] = 1'b1;
        end
        y1 = ~y1;
    end else begin
        y1 = 0;
    end
    if (xcor1 != 0) begin
        for (i = 0; i < WIDTH; i = i + 1) begin
            if (i < xcor1-1)
                x1[i] = 1'b0;
            else
                x1[i] = 1'b1;
        end
        x1 = ~x1;
    end else begin
        x1 = 0;
    end
    cycle_count = cycle_counts - 1;
    if(y1[image_height - 2] && x1[image_width-2])done = 1'b1;
    else done = 1'b0; 
end
    
endmodule