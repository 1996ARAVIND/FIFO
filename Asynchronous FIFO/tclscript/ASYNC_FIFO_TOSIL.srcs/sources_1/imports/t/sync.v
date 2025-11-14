`timescale 1ns/10ps
module sync #(parameter ADDR_WIDTH =32'hb)
	     (
	     input                wr_clk           ,
         input                wr_reset_n       ,
         input                rd_clk           ,
         input                rd_reset_n       ,
         input [ADDR_WIDTH:0] rd_ptr           ,
         input [ADDR_WIDTH:0] rd_bin           ,
         input [ADDR_WIDTH:0] wr_ptr           ,
         output[ADDR_WIDTH:0] rdptr_in_wr_clk  ,
         output[ADDR_WIDTH:0] wrptr_in_rd_clk  ,
         output[ADDR_WIDTH:0] rdbin_in_wr_clk
     	  );

reg [ADDR_WIDTH:0] rdptr_in_wr_clk_reg1;
reg [ADDR_WIDTH:0] rdptr_in_wr_clk_reg2;
reg [ADDR_WIDTH:0] wrptr_in_rd_clk_reg1;
reg [ADDR_WIDTH:0] wrptr_in_rd_clk_reg2;
reg [ADDR_WIDTH:0] rdbin_in_wr_clk_reg1;
reg [ADDR_WIDTH:0] rdbin_in_wr_clk_reg2;


always @(negedge wr_reset_n or posedge wr_clk) begin
	if (!wr_reset_n) begin
		rdptr_in_wr_clk_reg1 <= {{ADDR_WIDTH+1'b1}{1'b0}};
		rdptr_in_wr_clk_reg2 <= {{ADDR_WIDTH+1'b1}{1'b0}};
   	end
   	else begin
		rdptr_in_wr_clk_reg1 <= rd_ptr;
		rdptr_in_wr_clk_reg2 <=rdptr_in_wr_clk_reg1;
   	end
end


always @(negedge rd_reset_n or posedge rd_clk) begin
	if (!rd_reset_n) begin
		wrptr_in_rd_clk_reg1 <= {{ADDR_WIDTH+1'b1}{1'b0}};
		wrptr_in_rd_clk_reg2 <= {{ADDR_WIDTH+1'b1}{1'b0}};
   	end
   	else begin
		wrptr_in_rd_clk_reg1 <= wr_ptr;
		wrptr_in_rd_clk_reg2<=wrptr_in_rd_clk_reg1;
   	end
end


always @(negedge wr_reset_n or posedge wr_clk) begin
	if (!wr_reset_n) begin
		rdbin_in_wr_clk_reg1 <= {{ADDR_WIDTH+1'b1}{1'b0}};
		rdbin_in_wr_clk_reg2 <= {{ADDR_WIDTH+1'b1}{1'b0}};
   	end
   	else begin
		rdbin_in_wr_clk_reg1 <= rd_bin;
		rdbin_in_wr_clk_reg2 <=rdbin_in_wr_clk_reg1;
   	end
end



assign rdptr_in_wr_clk = rdptr_in_wr_clk_reg2;
assign wrptr_in_rd_clk = wrptr_in_rd_clk_reg2;
assign rdbin_in_wr_clk = rdbin_in_wr_clk_reg2;

endmodule

