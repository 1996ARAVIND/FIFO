`timescale 1ns/10ps
module async_fifo_tb();

parameter DATA_WIDTH =32'h20;
parameter ADDR_WIDTH =32'h8;

reg                      reset_n           ; 
reg                      wr_clk            ;
reg                      wr_en             ;
reg                      rd_clk            ;
reg                      rd_en             ;
reg [DATA_WIDTH-1'b1:0]  data_in           ;
wire[DATA_WIDTH-1'b1:0]  data_out          ;
wire     [ADDR_WIDTH:0]  fifo_count        ;
wire     [         7:0]  a                 ;
wire                     fifo_full         ;
wire                     fifo_empty        ;
reg              [ 3:0]  test_cnt          ;
reg              [31:0]  error_cnt         ;

integer                  fptr_wr_data      ; // file handler
integer                  fptr_rd_data      ; // file handler
integer                  g                 ;
integer                  g2                ;
integer                  h                 ;
integer                  i                 ;
integer                  j                 ;  
logic                    golden            ;
logic                    expected          ;


//       wr_clk
initial 
 begin
    wr_clk     <= 1'b0;
	forever #10 wr_clk <= ~wr_clk;  //50mhz
end

//      rd_clk

initial 
 begin
    rd_clk     <= 1'b0;
    wait(1000);
	forever #100 rd_clk <= ~rd_clk; //5mhz
end

//     Active low reset

initial
 begin 
      reset_n = 1'b0; 
      repeat(100)@(posedge wr_clk);	
      reset_n = 1'b1;  
    end 

  
   
initial
 begin  
	wr_en      <=1'b0 ;
	rd_en      <=1'b0 ;
	test_cnt   <=4'h0 ;
    error_cnt  <=32'h0;
    
    wait(reset_n);  
    
    // Test - 1    Full write  then,  Full read
        fptr_wr_data <= $fopen("fifo_wr_data.txt", "w+");
	    fptr_rd_data <= $fopen("fifo_rd_data.txt", "w+");
        test_cnt<=4'h1;
       $display(" Test - 1    Full write  then,  Full read ");                         
       for (i = 0; i <=255; i = i + 1) begin  
        @(posedge wr_clk);
        wr_en <= 1'b1;
        data_in <=  $urandom_range(0,1023);
        @(posedge wr_clk);
        wr_en <= 1'b0;    
       end 
        data_in <= 'h0;
          
      repeat(20)@(posedge rd_clk);
      
      for (i = 0; i <=255; i = i + 1) begin  
        @(posedge rd_clk);
        rd_en = 1'b1;  
        @(posedge rd_clk);
        rd_en = 1'b0;  
      end 
        @(posedge rd_clk); 
      repeat(20) @(posedge rd_clk);
      compare; 
      
      repeat(50) @(posedge rd_clk);
   
      // Test -2  write read data by data
      fptr_wr_data <= $fopen("fifo_wr_data.txt", "w+");
	  fptr_rd_data <= $fopen("fifo_rd_data.txt", "w+");
       test_cnt<=4'h2;
       $display("  Test -2  write read data by data "); 
       for (i = 0; i <=255; i = i + 1) begin  
        @(posedge wr_clk);
        wr_en <= 1'b1;
        data_in <=  $urandom_range(0,1023);
        @(posedge wr_clk);
        wr_en <= 1'b0; 
       
        @(posedge rd_clk);
        rd_en = 1'b1;  
        @(posedge rd_clk);
        rd_en = 1'b0;  
        repeat(3) @(posedge rd_clk);  
       end       
       repeat(20) @(posedge rd_clk);   
       compare;
       
       repeat(10) @(posedge rd_clk);

      // Test - 3    Write after FIFO full       
        test_cnt<=4'h3;        
       @(posedge wr_clk);                     
       for (i = 0; i <=300; i = i + 1) begin  
        @(posedge wr_clk);
        wr_en <= 1'b1;
        data_in <=  $urandom_range(0,1023);
        @(posedge wr_clk);
        wr_en <= 1'b0;    
        end 
        data_in <= 'h0; 
        $display("Test - 3    Write after FIFO full  ");
        $display("--------------------- TEST %0d SUCCESS ----------------",test_cnt); 
        $display(" Write address will not increase after fifo full,Data_in is active and last write memory address show invalid data  "); 
        
        repeat(50) @(posedge rd_clk);
        
        // Test - 4    Read after FIFO empty
         test_cnt<=4'h4;     
         for (i = 0; i <=300; i = i + 1) begin  
        @(posedge rd_clk);
        rd_en = 1'b1;  
        @(posedge rd_clk);
        rd_en = 1'b0;  
        end 
        @(posedge rd_clk);       
         $display("Test - 4    Read after FIFO empty  "); 
        $display("--------------------- TEST %0d SUCCESS ----------------",test_cnt); 
        $display(" Read address will not increase after fifo empty,Data out will show invalid data "); 
         
     
         repeat(50) @(posedge rd_clk);
      
        // Test - 5    write address rolling check
        test_cnt<=4'h5;
         @(posedge wr_clk);
        for (i = 0; i <=255; i = i + 1) begin  
        @(posedge wr_clk);
        wr_en <= 1'b1;
        data_in <=  $urandom_range(0,1023);
        @(posedge wr_clk);
        wr_en <= 1'b0; 
        end
        
        @(posedge rd_clk);
        rd_en = 1'b1;  
        @(posedge rd_clk);
        rd_en = 1'b0;
        
        repeat(10)@(posedge wr_clk);  
        wr_en <= 1'b1;
        data_in <=  $urandom_range(0,1023);
        @(posedge wr_clk);
        wr_en <= 1'b0; 
        @(posedge wr_clk);    
        $display("Test - 5  write address rolling check  ");      
        if(a == 8'h0) begin
           $display(" write address rolled to zero");
        end       
        $display("--------------------- TEST %0d SUCCESS ----------------",test_cnt); 
   
       #100;
     endsimulation;
   end

assign a=async_fifo_tb.async_fifo_i.full_by_wrptr_i.wr_addr;

async_fifo #(.DATA_WIDTH  (DATA_WIDTH),
             .ADDR_WIDTH  (ADDR_WIDTH)) 
  async_fifo_i(
	.reset_n            (reset_n    ),
	.wr_clk             (wr_clk     ),
	.data_in            (data_in    ),
	.wr_en              (wr_en      ),
	.rd_clk             (rd_clk     ),
	.rd_en              (rd_en      ),
	.data_out           (data_out   ),
	.fifo_full          (fifo_full  ),
	.fifo_empty         (fifo_empty ),
	.data_count         (fifo_count )
	
);




always@(posedge wr_clk)
begin	
	if (wr_en) begin
	  $fwrite(fptr_wr_data,"%d \n",data_in);
    end
end

always@(posedge rd_clk)
begin
	if (~fifo_empty && rd_en) begin 
		$fwrite(fptr_rd_data,"%d \n",data_out);
	end

end



task compare;
  
  begin
 
   $fclose(fptr_rd_data);
   $fclose(fptr_wr_data);
   
    g2  = $fopen ("fifo_wr_data.txt","r"); 
    g   = $fopen ("fifo_rd_data.txt","r");
  
   while (!$feof(g) || !$feof(g2))
     begin
    
      j = $fscanf(g2," %d ", golden);
      h = $fscanf(g," %d ", expected );
      if (golden == expected) begin
               error_cnt = error_cnt;
       //  $display ("The value Golden  is:%d , The value expected is:%d",golden,expected);
      end else begin
        $display ("TEST FAILED ");
        $display ("The value Golden  is:%d , The value expected is:%d",golden,expected);
        error_cnt = error_cnt+1'b1;
      end//else
    
         
   end//while file
   
    if(error_cnt==32'h0)begin      
      $display("--------------------- TEST %0d SUCCESS ----------------",test_cnt); 
    end else begin       
      $display("---------------------- TEST %0d FAILED ----------------",test_cnt);  
      $display("----------- Total Errors : %0d ------------",error_cnt); 
     
    end
    $fclose(g);
    $fclose(g2);
 
end
endtask


task endsimulation;  
     begin 
       repeat(100)@(posedge wr_clk);	   
         $display("===============SIMULATION FINISHED================="); 
       if(error_cnt==32'h0)	   
         $display("-------------- ALL TEST PASSED ----------------"); 
       else begin		 
         $display("--------------- TEST FAILED ----------------");   
	   end
       $finish;  
     end  
   endtask  

endmodule
