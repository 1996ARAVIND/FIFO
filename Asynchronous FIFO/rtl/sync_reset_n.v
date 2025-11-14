`timescale 1ns/10ps
module sync_reset 
  ( 
    input  wr_clk            ,
    input  rd_clk            ,
    input  async_reset_n     ,
    output sync_wr_reset_n   ,
    output sync_rd_reset_n   
  );



reg reset_n1;
reg reset_n2;
reg reset_n3;
reg reset_n4;

assign sync_wr_reset_n = reset_n2;
assign sync_rd_reset_n = reset_n4;

always @(posedge wr_clk or negedge async_reset_n)  begin
	if (!async_reset_n) begin
		reset_n1 <= 1'd0;
		reset_n2 <= 1'b0;	
	end
	else begin
		reset_n1 <= 1'b1;
		reset_n2 <= reset_n1;
	end
end

always @(posedge rd_clk or negedge async_reset_n)  begin
	if (!async_reset_n) begin
		reset_n3 <= 1'd0;
		reset_n4 <= 1'b0;	
	end
	else begin
		reset_n3 <= 1'b1;
		reset_n4 <= reset_n3;
	end
end

endmodule

