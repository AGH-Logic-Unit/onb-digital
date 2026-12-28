`timescale 1ns/1ps

module t_sync_fifo;
	
	reg clk = 0;
    reg rst_n = 1;
    reg wr_en = 0;
    reg [7:0] wr_data = 8'h55;
    wire full, almost_full, empty, almost_empty;
    reg rd_en = 0;
 	reg [7:0] rd_data;
 	wire [4:0] occupancy;
    
    // dump waves into file
    initial begin
       $dumpfile("output/wave.fst");
       $dumpvars(0, clk, rst_n, wr_en, wr_data, full, almost_full, rd_en, rd_data, empty, almost_empty, occupancy);
    end
    
    // instatiate FIFO module
    sync_fifo DeviceUnderTest (.clk, .rst_n, .wr_en, .wr_data, .full, .almost_full, .rd_en, .rd_data, .empty, .almost_empty, .occupancy);
	
	// generate clock
    always begin
        #1 clk <= ~clk;
    end
    
    // randomly strobe control signals
    always_ff @(posedge clk) begin
    	wr_en <= ($random % 16) == 0;
    	rd_en <= ($random % 16) == 1;
    	wr_data <= $random;
    	rst_n <= ($random % 128) != 0;
    end

    initial #2000 $finish;

endmodule
