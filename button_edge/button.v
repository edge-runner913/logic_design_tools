module button (
	input clk,
    input rst_n,
	input btn,
    output reg out
);
	reg sync_1, sync_2; // temp_store

	reg [20:0] count;
	always @(posedge clk, negedge rst_n) begin // when a signal lasts over 20ms
		if (!rst_n) begin	// well, one-clock delay seems safer?
			sync_1 <= 0;
			sync_2 <= 0;
			count <= 0; 
			out <= 0;
		end else begin 
			sync_1 <= btn;
			sync_2 <= sync_1;	
			if (sync_2 == out) begin
				count <= 0; 
			end else begin
				count <= count + 1; 
				if (count == 21'd500_000) begin
					count <= 0; 
					out <= sync_2;
				end
			end
		end
	end
endmodule