`timescale 1ns/1ps

module t_debounce_edge_detect;
	
    logic clk = 0;
    logic rst_n = 1;
    logic sig_in = 0;
    logic sig_debounced;
    logic edge_rise;
    logic edge_fall;
    
    // dump waves into the file
    initial begin
       $dumpfile("output/wave.fst");
       $dumpvars(0, clk, rst_n, sig_in, sig_debounced, edge_rise, edge_fall);
    end
    
    // instatiate debouncer module
    debounce_edge_detect #(.CLK_FREQ_HZ(2_000), .STABLE_TIME_MS(20)) DeviceUnderTest (.clk, .rst_n, .sig_in, .sig_debounced, .edge_rise, .edge_fall);
	
	// generate clock
    always begin
        #1 clk <= ~clk;
    end
    
    reg currLevel = 1;
    integer i;
    
    // randomly strobe control signals
    always @(posedge clk) begin
    
    	// generate button-like waveforms
    	if(($random % 64) == 0) begin
    		i = 0;
    		while(i < 32) begin
    			#0.8 sig_in <= ($random % 2) == 0;
    			i = i + 1;
    		end
    		if(($random % 2) == 0) begin
				currLevel <= ~currLevel;
				sig_in <= currLevel;
			end
    		#20;
    	end
    end
    
    // randomly reset debouncer
    always @(posedge clk) rst_n <= ($random % 128) != 0;
	
    initial #10000 $finish;

endmodule
