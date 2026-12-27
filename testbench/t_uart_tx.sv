`timescale 1ns/1ps

module t_uart_tx;
	
    reg clk = 1'b0;
    reg rst_n = 1'b0;
	reg [7:0] tx_data = 8'b0;
	reg tx_valid = 1'b0;
	wire tx_ready;
	wire txd;
    
    // dump waves into the file
    initial begin
       $dumpfile("output/wave.fst");
       $dumpvars(0, clk, rst_n, tx_data, tx_valid, tx_ready, txd);
    end
    
    // instatiate UART module
    uart_tx #(.CLK_FREQ_HZ(2_000_000), .BAUD_RATE(1_000_000)) DeviceUnderTest (.clk, .rst_n, .tx_data, .tx_valid, .tx_ready, .txd);
	
	// generate clock
    always begin
        #1 clk <= ~clk;
    end
    
    // randomly strobe control signals
    always_ff @(posedge clk) begin
    	tx_valid <= ($random % 16) == 0;
    	tx_data <= $random;
    	rst_n <= ($random % 64) != 0;
    end 

    initial #1000 $finish;

endmodule
