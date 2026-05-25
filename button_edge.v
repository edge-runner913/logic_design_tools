// === button debouncing and edge detection ===

// output a single clock pulse when button is pressed
module button_edge ( 
	input clk,
	input rst_n,
	input btn,
	input neg,
	output out
);
	wire signal;
	// setting confirmation button
	button btnCenter ( 
		.clk(clk),
		.rst_n(rst_n),
		.btn(btn),
		.out(signal)
	);

	// 用來儲存上一個時鐘週期的狀態，then 常開只會偵測一次
	edge_trigger POS_left (
		.signal_in(signal),
		.neg(neg),
		.clk(clk),
		.rst_n(rst_n),
		.signal_out(out)
	);
endmodule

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

module edge_trigger (
	input signal_in,
	input neg,
	input clk,
	input rst_n,
	output signal_out
);
	// 用來儲存上一個時鐘週期的狀態，then 常開只會偵測一次
	reg prev; 
	always @(posedge clk, negedge rst_n) begin
        if (!rst_n) begin
            prev <= 0;
        end else begin
            prev <= signal_in;
        end
    end
	assign signal_out = (signal_in == 1 ^ neg) && (prev == 0 ^ neg);
endmodule

// Delayed Auto Shift (DAS) for button hold pulse
module DAS (
	input signal_in,
	input clk,
	input rst_n,
	output reg short_signal,
	output reg signal_out
);
	reg [26:0] counter; // 30-bit counter for 100,000,000 cycles
	reg [1:0] state; // 0: wait for press, 01: wait for release, 11: stay until next press

	// FSM for DAS
	always @(posedge clk, negedge rst_n) begin
		if (!rst_n) begin
			state <= 2'b00;
			short_signal <= 0;
			signal_out <= 0;
			counter <= 0;
		end else if (!signal_in) begin
			state <= 2'b00;
			short_signal <= 0;
			signal_out <= 0;
			counter <= 0;
		end else if (state == 2'b00) begin
			state <= 2'b01;
			short_signal <= 1;
			counter <= 0;
		end else if (state == 2'b01 && counter == 50_000_000) begin
			state <= 2'b11;
			signal_out <= 1;
			counter <= 0;
		end else if (state == 2'b11 && counter == 10_000_000) begin
			signal_out <= 1;
			counter <= 0;
		end else begin
			counter <= counter + 1;
			short_signal <= 0;
			signal_out <= 0;
		end
	end
endmodule