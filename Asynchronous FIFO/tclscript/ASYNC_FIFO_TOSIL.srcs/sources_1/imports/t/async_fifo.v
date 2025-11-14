
`timescale 1ns/10ps
module async_fifo#(
parameter DATA_WIDTH = 32'h4,
parameter ADDR_WIDTH = 32'hb
 )
(
input                      reset_n                   ,  //reset
input                      wr_clk                    ,  //write clock
input                      rd_clk                    ,  //read_clock
input  [DATA_WIDTH-1'b1:0] data_in                   ,  //input data to FIFO
input                      wr_en                     ,  //write enable
input                      rd_en                     ,  //read enable
output                     fifo_empty                ,  //fifo empty
output                     fifo_full                 ,  //fifo full
output [DATA_WIDTH-1'b1:0] data_out                  ,  //read data from FIFO
output      [ADDR_WIDTH:0] data_count                   //No of data remains in FIFO   
);                                                

reg         [ADDR_WIDTH:0] fifo_count                ;	  
wire  [ADDR_WIDTH-1'b1 :0] rd_addr                   ;
wire  [ADDR_WIDTH-1'b1 :0] wr_addr                   ;
wire     [ADDR_WIDTH   :0] rd_ptr                    ;
wire     [ADDR_WIDTH   :0] wr_ptr                    ;
wire     [ADDR_WIDTH   :0] rd_bin                    ;
wire     [ADDR_WIDTH   :0] rdbin_in_wr_clk           ;
wire     [ADDR_WIDTH   :0] wr_bin                    ;
wire     [ADDR_WIDTH   :0] wrptr_in_rd_clk           ;
wire     [ADDR_WIDTH   :0] rdptr_in_wr_clk           ;
wire     [        31   :0] max_count                 ;
wire                       rd_reset_n                ;
wire                       wr_reset_n                ;
                             



sync_reset   sync_reset_i (
       .async_reset_n     (reset_n                 ),
       .wr_clk            (wr_clk                  ),
       .rd_clk            (rd_clk                  ),
       .sync_wr_reset_n   (wr_reset_n              ),
       .sync_rd_reset_n   (rd_reset_n              )
    );


fifo #(.DATA_WIDTH(DATA_WIDTH),.ADDR_WIDTH(ADDR_WIDTH))
      
      fifo_i(
         .rd_data        (data_out                 ),
         .wr_data        (data_in                  ),
         .rd_addr        (rd_addr                  ),
         .wr_addr        (wr_addr                  ),
         .wr_clk         (wr_clk                   ),
         .wr_en          (wr_en                    ),
         .wr_full        (fifo_full                ),
         .wr_reset_n     (wr_reset_n               )
            
        );

empty_by_rdptr #(.ADDR_WIDTH(ADDR_WIDTH)) 
        
        empty_by_rdptr_i(
         .empty          (fifo_empty               ),
         .rd_addr        (rd_addr                  ),
         .rd_ptr         (rd_ptr                   ),
         .rd_bin         (rd_bin                   ),
         .wrptr_in_rd_clk(wrptr_in_rd_clk          ),
         .rd_en          (rd_en                    ),
         .rd_clk         (rd_clk                   ),
         .rd_reset_n     (rd_reset_n               )            
          );

full_by_wrptr #(.ADDR_WIDTH(ADDR_WIDTH)) 
          full_by_wrptr_i(
         .full           (fifo_full               ),
         .wr_addr        (wr_addr                 ),
         .wr_ptr         (wr_ptr                  ),
         .wr_bin         (wr_bin                  ),
         .rdptr_in_wr_clk(rdptr_in_wr_clk         ),
         .wr_en          (wr_en                   ),
         .wr_clk         (wr_clk                  ),
         .wr_reset_n     (wr_reset_n              )
             
          );

sync #(.ADDR_WIDTH(ADDR_WIDTH)) sync_i(

         .wr_clk         (wr_clk                  ),
         .wr_reset_n     (wr_reset_n              ),
         .rd_clk         (rd_clk                  ),
         .rd_reset_n     (rd_reset_n              ),    
         .rd_ptr         (rd_ptr                  ),
         .wr_ptr         (wr_ptr                  ),
         .rd_bin         (rd_bin                  ), 
         .rdptr_in_wr_clk(rdptr_in_wr_clk         ),
         .wrptr_in_rd_clk(wrptr_in_rd_clk         ),        
         .rdbin_in_wr_clk(rdbin_in_wr_clk         )         
          );


 
//fifo count

always @(posedge wr_clk or negedge reset_n)  begin
    if (!reset_n) begin
        fifo_count <= {{ADDR_WIDTH}{1'b0}};
    end else if (wr_bin[ADDR_WIDTH]^rdbin_in_wr_clk[ADDR_WIDTH])begin
        fifo_count <= max_count[ADDR_WIDTH:0] + wr_bin[ADDR_WIDTH-1'b1 :0] - rdbin_in_wr_clk[ADDR_WIDTH-1'b1 :0];
    end else begin
        fifo_count <= {{1'b0}, wr_bin[ADDR_WIDTH-1'b1 :0] - rdbin_in_wr_clk[ADDR_WIDTH-1'b1 :0] };

    end
end

assign max_count  =  1<<ADDR_WIDTH;
assign data_count =  fifo_count   ;


endmodule
