`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.07.2025 18:53:28
// Design Name: 
// Module Name: axi_stream_image_sink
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

module axi_stream_image_sink #(
    parameter DATA_WIDTH = 8
)(
    input wire aclk,
    input wire aresetn,
    input wire [DATA_WIDTH-1:0] tdata,
    output reg [DATA_WIDTH-1:0] pixels_data,
    input wire tvalid,
    output wire tready,
    input wire tlast
);

    assign tready = 1'b1; 
    integer i;
    always @(posedge aclk) begin
        if (!aresetn) begin
        end else if (tvalid && tready) begin
            for (i = 0; i < DATA_WIDTH; i = i + 1) begin
                if (tdata[i]) begin
                    pixels_data[i] = 1;
                end else begin
                    pixels_data[i] = 0;
                end
            end
        end
    end
endmodule
