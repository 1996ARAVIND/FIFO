`timescale 1ns/10ps
module full_by_wrptr #(parameter ADDR_WIDTH =32'hb)
	     (
     input                      wr_clk,
     input                      wr_reset_n,
     input                      wr_en,
     input       [ADDR_WIDTH:0] rdptr_in_wr_clk,
     output [ADDR_WIDTH-1'b1:0] wr_addr,
     output      [ADDR_WIDTH:0] wr_ptr,
     output reg  [ADDR_WIDTH:0] wr_bin,
     output reg                 full

);


reg  [ADDR_WIDTH:0] wrptr_reg  ;
wire [ADDR_WIDTH:0] wrgray_next;
wire [ADDR_WIDTH:0] wrbin_next ;


always @(negedge wr_reset_n or posedge wr_clk) begin
	if (!wr_reset_n) begin
		wr_bin <= {{ADDR_WIDTH+1'b1}{1'b0}};
		wrptr_reg <= {{ADDR_WIDTH+1'b1}{1'b0}};
   	end
   	else begin
		wr_bin <= wrbin_next;
		wrptr_reg <= wrgray_next;
	end
end

// B2GRAY AND G2BIN conversion

assign wrbin_next = wr_bin + (wr_en & ~full);
assign wrgray_next = (wrbin_next >>1) ^ wrbin_next;

wire full_val = (wrgray_next == {~rdptr_in_wr_clk[ADDR_WIDTH:ADDR_WIDTH-1],rdptr_in_wr_clk[ADDR_WIDTH-2:0]});

always @(posedge wr_clk or negedge wr_reset_n) begin
	if (!wr_reset_n) full <= 1'b0;
	else full <= full_val;
end

assign wr_ptr = wrptr_reg;
assign wr_addr = wr_bin[ADDR_WIDTH-1'b1:0];


endmodule

