`timescale 1ns/10ps
module empty_by_rdptr #(parameter ADDR_WIDTH =32'hb)
	 (
    input                           rd_clk           ,
    input                           rd_reset_n       ,
    input                           rd_en            ,
    input            [ADDR_WIDTH:0] wrptr_in_rd_clk  ,   
    output      [ADDR_WIDTH-1'b1:0] rd_addr          ,
    output           [ADDR_WIDTH:0] rd_ptr           ,           
    output reg       [ADDR_WIDTH:0] rd_bin           ,
    output reg                      empty 
     );






reg  [ADDR_WIDTH:0] rdptr_reg  ;
wire [ADDR_WIDTH:0] rdgray_next;
wire [ADDR_WIDTH:0] rdbin_next ;




always @(negedge rd_reset_n or posedge rd_clk) begin
	if (!rd_reset_n) begin
		rd_bin <= {{ADDR_WIDTH+1'b1}{1'b0}};
		rdptr_reg <= {{ADDR_WIDTH+1'b1}{1'b0}};
   	end
   	else begin
		rd_bin <= rdbin_next;
		rdptr_reg <= rdgray_next;
	end
end

// B2GRAY AND G2BIN conversion

assign rdbin_next = rd_bin + (rd_en & ~ empty);
assign rdgray_next = (rdbin_next >>1) ^ rdbin_next;

wire empty_val = (rdgray_next == wrptr_in_rd_clk);

always @(posedge rd_clk or negedge rd_reset_n) begin
	if (!rd_reset_n) empty <= 1'b1;
	else empty <= empty_val;
end

assign rd_ptr = rdptr_reg;
assign rd_addr = rd_bin[ADDR_WIDTH-1'b1:0];


endmodule

