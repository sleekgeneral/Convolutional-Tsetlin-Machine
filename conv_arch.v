`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09.07.2025 17:01:03
// Design Name: 
// Module Name: conv_arch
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


module conv_arch(
    clk,rst,stride,pe_en,class_no,patch_size,clause_no,clause_op,prev_clause_op,bram_addr_a,clause_act,clause_done,clauses,clause_write,wea,
    processor_in1,processor_in2,processor_in3,processor_in4,processor_in5,processor_in6,processor_in7,processor_in8,
    p1y1,p1x1,p2y1,p3y1,p4y1,p5y1,p6y1,p7y1,p8y1,
    processor_out1,processor_out2,processor_out3,processor_out4,processor_out5,processor_out6,processor_out7,processor_out8,
    po1x,po1y,po2y,po3y,po4y,po5y,po6y,po7y,po8y
    );
    parameter  IMG_WIDTH = 32, IMG_HEIGHT = 32,CLAUSEN = 5,CLASSN = 3,
               CLAUSE_WIDTH = (35 + IMG_HEIGHT + IMG_WIDTH)*2;
    input clk,rst;
    input [$clog2(CLAUSEN):0] clause_no;
    input [$clog2(CLASSN):0] class_no;
    input [2:0] stride;
    input [$clog2(CLAUSEN):0]clauses;
    wire [7:0] conv_enable;
    input [7:0] pe_en;
    input [6:0] processor_in1,processor_in2,processor_in3,processor_in4,processor_in5,processor_in6,processor_in7,processor_in8;
    input wire [IMG_WIDTH - 1:0] p1x1;
    input wire [IMG_HEIGHT - 1:0] p1y1,p2y1,p3y1,p4y1,p5y1,p6y1,p7y1,p8y1;
    input [2:0] patch_size;
    input prev_clause_op;
    output reg clause_op;
    output reg [6:0] processor_out1,processor_out2,processor_out3,processor_out4,processor_out5,processor_out6,processor_out7,processor_out8;
    output reg [IMG_WIDTH - 1:0] po1x;
    output reg [IMG_HEIGHT - 1:0] po1y,po2y,po3y,po4y,po5y,po6y,po7y,po8y;
    wire [7:0] bclause_op;
    input clause_act;
    input [CLAUSE_WIDTH - 1:0]clause_write;
    output reg clause_done;
    input wea;//start the whole design once clauses are taken in
    input [$clog2(CLAUSEN*CLASSN):0]bram_addr_a;
    
    reg rst_n;
    reg [IMG_HEIGHT - 1:0] nypos[0:7];
    reg [IMG_WIDTH - 1:0] nxpos;
    wire [$clog2(CLAUSEN*CLASSN):0]bram_addr;
    wire [(CLAUSE_WIDTH)-1:0]clause;
    reg Xmatch;
    reg Ymatch[0:7];
    reg [27:0] Xpos_mask,Ypos_mask,nYpos_mask,nXpos_mask;
    reg [48:0]patch_rule_1;
    reg [48:0]patch_neg_rule_1;
    
    assign bram_addr = class_no * clauses + clause_no;
        genvar idx;
    blk_mem_gen_0 clause_inp (
        .clka(clk),            
        .ena(wea && !rst),               
        .wea(wea),            
        .addra(bram_addr_a),   
        .dina(clause_write),           
        .clkb(clk),           
        .enb(!(wea||rst)),               
        .addrb(bram_addr),   
        .doutb(clause)        
    );
generate
      for (idx = 0; idx < 8; idx = idx + 1) begin : conv_enable_gen
            conv_enable_generation CE(
                .clk(clk),
                .rst(rst_n || (wea || rst)),
                .stride(stride),
                .patch_size(patch_size),
                .pe_enable(pe_en[idx]),
                .conv_enable(conv_enable[idx])
            );
        end
    endgenerate
    
always @(posedge clk)begin
     nypos[0] = ~p1y1;
     nypos[1] = ~p2y1;
     nypos[2] = ~p3y1;
     nypos[3] = ~p4y1;
     nypos[4] = ~p5y1;
     nypos[5] = ~p6y1;
     nypos[6] = ~p7y1;
     nypos[7] = ~p8y1;
     nxpos = ~p1x1;
     
    patch_rule_1 = 1'b0;
    patch_neg_rule_1 = 0;
    if (patch_size == 3) begin
    patch_rule_1[2:0]   = clause[60:58];
    patch_rule_1[9:7]   = clause[63:61];
    patch_rule_1[16:14] = clause[66:64]; // neg patch and patch pixels extraction from clause

    patch_neg_rule_1[2:0]   = clause[127:125];
    patch_neg_rule_1[9:7]   = clause[130:128];
    patch_neg_rule_1[16:14] = clause[133:131];
    end
    
    else if (patch_size == 5) begin
    patch_rule_1[4:0]    = clause[58:54];
    patch_rule_1[11:8]   = clause[63:59];
    patch_rule_1[18:14]  = clause[68:64];
    patch_rule_1[25:21]  = clause[73:69];
    patch_rule_1[32:28]  = clause[78:74];

    patch_neg_rule_1[4:0]    = clause[137:133];
    patch_neg_rule_1[11:7]   = clause[142:138];
    patch_neg_rule_1[18:14]  = clause[147:143];
    patch_neg_rule_1[25:21]  = clause[152:148];
    patch_neg_rule_1[32:28]  = clause[157:153];
    end

    else begin
                patch_rule_1 = clause[98:50];//neg patch and patch pixels extraction from clause
                patch_neg_rule_1 = clause[197:149];
    end
    
if (patch_size == 3'd3) begin
        Ypos_mask  = clause[28:0];
        Xpos_mask  = clause[57:29];
        nYpos_mask = clause[95:67];
        nXpos_mask = clause[124:96];
end else if (patch_size == 3'd5) begin
        Ypos_mask  = clause[26:0];
        Xpos_mask  = clause[53:27];
        nYpos_mask = clause[105:79];
        nXpos_mask = clause[132:106];
end else if (patch_size == 3'd7) begin
        Ypos_mask = clause[24:0];
        Xpos_mask = clause[49:25];
        nYpos_mask = clause[123:99];
        nXpos_mask = clause[148:124];
end else begin
    Ypos_mask  = 1'bx;
    Xpos_mask  = 1'bx;
    nYpos_mask = 1'bx;
    nXpos_mask = 1'bx;
end

    Xmatch  = ((p1x1 & Xpos_mask ) == Xpos_mask ) && ((nxpos & nXpos_mask) == nXpos_mask);
    Ymatch[0]  = ((p1y1  & Ypos_mask ) == Ypos_mask ) && ((nypos[0] & nYpos_mask) == nYpos_mask);
    Ymatch[1]  = ((p2y1  & Ypos_mask ) == Ypos_mask ) && ((nypos[1] & nYpos_mask) == nYpos_mask);
    Ymatch[2]  = ((p3y1  & Ypos_mask ) == Ypos_mask ) && ((nypos[2] & nYpos_mask) == nYpos_mask);
    Ymatch[3]  = ((p4y1  & Ypos_mask ) == Ypos_mask ) && ((nypos[3] & nYpos_mask) == nYpos_mask);
    Ymatch[4]  = ((p5y1  & Ypos_mask ) == Ypos_mask ) && ((nypos[4] & nYpos_mask) == nYpos_mask);
    Ymatch[5]  = ((p6y1  & Ypos_mask ) == Ypos_mask ) && ((nypos[5] & nYpos_mask) == nYpos_mask);
    Ymatch[6]  = ((p7y1  & Ypos_mask ) == Ypos_mask ) && ((nypos[6] & nYpos_mask) == nYpos_mask);
    Ymatch[7]  = ((p8y1  & Ypos_mask ) == Ypos_mask ) && ((nypos[7] & nYpos_mask) == nYpos_mask);
    
    if(!(wea || rst)) clause_done <= clause_act;
    else clause_done <= 1'b0;
    rst_n <= rst || !(clause_act)||wea;
    clause_op <= (prev_clause_op||bclause_op[0]||bclause_op[1]||bclause_op[2]||bclause_op[3]||bclause_op[4]||bclause_op[5]|| bclause_op[6]||bclause_op[7]);
    processor_out1 <= processor_in1;
    processor_out2 <= processor_in2;
    processor_out3 <= processor_in3;
    processor_out4 <= processor_in4;
    processor_out5 <= processor_in5;
    processor_out6 <= processor_in6;
    processor_out7 <= processor_in7;
    processor_out8 <= processor_in8;
    po1x <= p1x1;
    po1y <= p1y1;
    po2y <= p2y1;
    po3y <= p3y1;
    po4y <= p4y1;
    po5y <= p5y1;
    po6y <= p6y1;
    po7y <= p7y1;
    po8y <= p8y1;
    end
    
    Convolution PE1 (clk, (wea || rst), conv_enable[0], pe_en[0], processor_in1, patch_size, patch_rule_1,patch_neg_rule_1,Xmatch,Ymatch[0],bclause_op[0]);
    Convolution PE2 (clk, (wea || rst), conv_enable[1], pe_en[1], processor_in2, patch_size, patch_rule_1,patch_neg_rule_1,Xmatch,Ymatch[1],bclause_op[1]);
    Convolution PE3 (clk, (wea || rst), conv_enable[2], pe_en[2], processor_in3, patch_size, patch_rule_1,patch_neg_rule_1,Xmatch,Ymatch[2],bclause_op[2]);
    Convolution PE4 (clk, (wea || rst), conv_enable[3], pe_en[3], processor_in4, patch_size, patch_rule_1,patch_neg_rule_1,Xmatch,Ymatch[3],bclause_op[3]);
    Convolution PE5 (clk, (wea || rst), conv_enable[4], pe_en[4], processor_in5, patch_size, patch_rule_1,patch_neg_rule_1,Xmatch,Ymatch[4],bclause_op[4]);
    Convolution PE6 (clk, (wea || rst), conv_enable[5], pe_en[5], processor_in6, patch_size, patch_rule_1,patch_neg_rule_1,Xmatch,Ymatch[5],bclause_op[5]);
    Convolution PE7 (clk, (wea || rst), conv_enable[6], pe_en[6], processor_in7, patch_size, patch_rule_1,patch_neg_rule_1,Xmatch,Ymatch[6],bclause_op[6]);
    Convolution PE8 (clk, (wea || rst), conv_enable[7], pe_en[7], processor_in8, patch_size, patch_rule_1,patch_neg_rule_1,Xmatch,Ymatch[7],bclause_op[7]);
    
endmodule