`timescale 1ns/10ps
module fifo #(
          parameter DATA_WIDTH = 32'h4,
	      parameter ADDR_WIDTH =32'hb
     )
	 (
	 input                     wr_clk     ,
     input                     wr_en      ,
     input                     wr_reset_n ,
     input                     wr_full    ,
     input [DATA_WIDTH-1'b1:0] wr_data    ,
     input [ADDR_WIDTH-1'b1:0] rd_addr    ,
     input [ADDR_WIDTH-1'b1:0] wr_addr    ,
     output[DATA_WIDTH-1'b1:0] rd_data
     );
	
    
     
     localparam DEPTH = 1<<ADDR_WIDTH;
     
     reg [DATA_WIDTH-1'b1:0] mem [0:DEPTH-1'b1];

    
     
     integer j;
     always @(negedge wr_reset_n or posedge wr_clk) begin
     	if (!wr_reset_n) begin
		for (j=0;j<DEPTH;j=j+1) begin
			mem[j] <= {DATA_WIDTH{1'b0}};
		end
	end
	else begin
		if (wr_en && !wr_full) mem[wr_addr] <= wr_data;
	end
    end
	
	 assign rd_data = mem[rd_addr];
	 
endmodule

