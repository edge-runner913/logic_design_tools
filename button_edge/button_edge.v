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