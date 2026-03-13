module tb_fifo;

///////////////////////////////////////////////////
///FIFO
///////////////////////////////////////////////////
reg clk = 0;
reg reset = 1;

//////////////////////////////////////////////////
// AXI WRITE ADDRESS CHANNEL
//////////////////////////////////////////////////

reg [31:0] awaddr;
reg [3:0]  awlen;
reg [2:0]  awsize;
reg [1:0]  awburst;
reg awvalid;
wire awready;

//////////////////////////////////////////////////
// AXI WRITE DATA CHANNEL
//////////////////////////////////////////////////

reg [31:0] wdata;
reg wlast;
reg wvalid;
wire wready;

//////////////////////////////////////////////////
// WRITE RESPONSE
//////////////////////////////////////////////////

wire [1:0] bresp;
wire bvalid;
reg bready;

//////////////////////////////////////////////////
// READ ADDRESS CHANNEL
//////////////////////////////////////////////////

reg [31:0] araddr;
reg [3:0]  arlen;
reg [2:0]  arsize;
reg [1:0]  arburst;
reg arvalid;
wire arready;

//////////////////////////////////////////////////
// READ DATA
//////////////////////////////////////////////////

wire [31:0] rdata;
wire rvalid;
wire rlast;
wire [1:0] rresp;
reg rready;

//////////////////////////////////////////////////
// FIFO STATUS
//////////////////////////////////////////////////

wire fifo_full;
wire fifo_empty;

//////////////////////////////////////////////////
// DUT
//////////////////////////////////////////////////

slave dut(

.clk(clk),
.reset(reset),

.awaddr(awaddr),
.awlen(awlen),
.awsize(awsize),
.awburst(awburst),
.awvalid(awvalid),
.awready(awready),

.wdata(wdata),
.wlast(wlast),
.wvalid(wvalid),
.wready(wready),

.bresp(bresp),
.bvalid(bvalid),
.bready(bready),

.araddr(araddr),
.arlen(arlen),
.arsize(arsize),
.arburst(arburst),
.arvalid(arvalid),
.arready(arready),

.rdata(rdata),
.rresp(rresp),
.rlast(rlast),
.rvalid(rvalid),
.rready(rready),

.fifo_full(fifo_full),
.fifo_empty(fifo_empty)

);


////////////////////////////////FIXED TESTBENCH////////////////////////////


//////////////////////////////////////////////////
// CLOCK
//////////////////////////////////////////////////

//always #5 clk = ~clk;

//////////////////////////////////////////////////
// TEST
//////////////////////////////////////////////////

//initial begin

////reset=1;

////awvalid=0;
////wvalid=0;
////arvalid=0;
////rready=0;
////bready=0;

//#20 
//reset=0;
//bready=1;
////////////////////////////////////////////////////
//// FIXED BURST WRITE
////////////////////////////////////////////////////

//$display("AXI FIXED WRITE");

//@(posedge clk)
//awaddr  = 32'h0000;
//awlen   = 6;        // 4 beats
//awsize  = 2;        // 4 bytes
//awburst = 2'b00;    // FIXED

//awvalid = 1;

//wait(awready);

//@(posedge clk);
//awaddr  = 32'h0000;
//awlen   = 0;        // 4 beats
//awsize  = 0;        // 4 bytes
//awburst = 2'b00;    // FIXED
//awvalid=0;

/////////////1///////////
//#23;
//@(posedge clk);

//if (wready) begin
//    wvalid = 1;
//    wdata  = $random;
//end else begin
//    $display("ERROR: W channel handshake not done - WREADY is LOW at time %0t", $time);
//end

//@(posedge clk);
//wvalid = 0;


/////////////2///////////
//#45;
//@(posedge clk);

//if (wready) begin
//    wvalid = 1;
//    wdata  = $random;
//end else begin
//    $display("ERROR: W channel handshake not done - WREADY is LOW at time %0t", $time);
//end

//@(posedge clk);
//wvalid = 0;


/////////////3///////////
//#35;
//@(posedge clk);

//if (wready) begin
//    wvalid = 1;
//    wdata  = $random;
//end else begin
//    $display("ERROR: W channel handshake not done - WREADY is LOW at time %0t", $time);
//end

//@(posedge clk);
//wvalid = 0;


/////////////4///////////
//#38;
//@(posedge clk);

//if (wready) begin
//    wvalid = 1;
//    wdata  = $random;
//end else begin
//    $display("ERROR: W channel handshake not done - WREADY is LOW at time %0t", $time);
//end

//@(posedge clk);
//wvalid = 0;


/////////////5///////////
//#25;
//@(posedge clk);

//if (wready) begin
//    wvalid = 1;
//    wdata  = $random;
//end else begin
//    $display("ERROR: W channel handshake not done - WREADY is LOW at time %0t", $time);
//end

//@(posedge clk);
//wvalid = 0;


/////////////6///////////
//#11;
//@(posedge clk);

//if (wready) begin
//    wvalid = 1;
//    wdata  = $random;
//end else begin
//    $display("ERROR: W channel handshake not done - WREADY is LOW at time %0t", $time);
//end

//@(posedge clk);
//wvalid = 0;

/////////////7///////////
//#17;
//@(posedge clk);

//if (wready) begin
//    wvalid = 1;
//    wdata  = $random;
//    wlast  = 1;
//end else begin
//    $display("ERROR: W channel handshake not done - WREADY is LOW at time %0t", $time);
//end

//@(posedge clk);
//wvalid = 0;
//wlast  = 0;
////////////////////////////////////////////////////
//// WAIT RESPONSE
////////////////////////////////////////////////////

//bready=1;
//wait(bvalid);

//@(posedge clk);

//bready=0;

//@(posedge clk);

//bready=1;
////////////////////////////////////////////////////
//// FIXED BURST READ
////////////////////////////////////////////////////

//$display("AXI FIXED READ");

//araddr=32'h0000;
//arlen=3;
//arsize=2;
//arburst=2'b00;

//arvalid=1;

//wait(arready);

//@(posedge clk);
//arvalid=0;

//rready=1;

//wait(rlast);

//@(posedge clk);

//rready=0;

//#50;

//$finish;

//end

////////////////////////////////////////////////////
//// MONITOR
////////////////////////////////////////////////////

//initial
//begin

//$monitor(
//"time=%0t FIFO_empty=%b FIFO_full=%b rdata=%h",
//$time,fifo_empty,fifo_full,rdata
//);

//end


////////////////////////////////INCREMENTAL TESTBENCH////////////////////////////


/////////////////////////////////////////////////
//RAM
/////////////////////////////////////////////////


//always #5 clk = ~clk;

//  initial begin
    
//    // Reset
//    #20 reset = 0;

//    // ---------------- WRITE ----------------
//    @(posedge clk);
//    awaddr  = 32'd10;
//    awlen   = 5;          // 6 beats
//    awsize  = 4;          // 5 bytes
//    awburst = 2'b01;      // INCR
//    awvalid = 1;

//    wait(awready);
//    @(posedge clk);
//    awaddr  = 32'd0;
//    awlen   = 0;          // 4 beats
//    awsize  = 0;          // 4 bytes
//    awburst = 2'b00;      // INCR
//    awvalid = 0;
    
//    #15
//    @(posedge clk);
//    // Send 4 data beats
//    wvalid = 1;
//    wdata  = $random;
//    @(posedge clk);
//    wvalid = 0;
    
//    #27
//    @(posedge clk);
//    wvalid = 1;
//    wdata  = $random;
//    @(posedge clk);
//    wvalid = 0;
    
//    #17
//    @(posedge clk);
//    wvalid = 1;
//    wdata  = $random;
//    @(posedge clk);
//    wvalid = 0;
    
//    #9
//    @(posedge clk);    
//    wvalid = 1;
//    wdata  = $random;
//    wlast = 1;   
//    @(posedge clk);
//    wvalid = 0;
//    wlast  = 0;

//    // Response
//    wait(bvalid);
//    bready = 1;
//    @(posedge clk);
//    bready = 0;

//    // ---------------- READ ----------------
//    @(posedge clk);
//    araddr  = 32'd10;
//    arlen   = 2;          // 4 beats
//    arsize  = 2;
//    arburst = 2'b01;
//    arvalid = 1;
    

//    wait(arready);
//    @(posedge clk);
//    araddr  = 32'd0;
//    arlen   = 0;          // 4 beats
//    arsize  = 0;
//    arburst = 2'b0;
//    arvalid = 0;
//    rready = 1;

//    wait(rlast);
//    @(posedge clk);
//    rready = 0;

//    #50 $finish;
//  end
 

////////////////////////////////WRAP TESTBENCH////////////////////////////

always #5 clk = ~clk;

initial begin

//////////////////////////////////////////////////
// RESET
//////////////////////////////////////////////////
awvalid = 0;
wvalid  = 0;
bready  = 0;
arvalid = 0;
rready  = 0;
wlast   = 0;

#20
reset = 0;

//////////////////////////////////////////////////
// WRITE ADDRESS (WRAP BURST)
//////////////////////////////////////////////////
@(posedge clk);
awaddr  = 32'b00011100;  // inside 0x10-0x1F block
awlen   = 3;             // 4 beats
awsize  = 3'b000;        // 4 bytes
awburst = 2'b10;         // WRAP
awvalid = 1;

wait(awready);
@(posedge clk);
awaddr  = 32'h0;  // inside 0x10-0x1F block
awlen   = 0;             // 4 beats
awsize  = 3'b000;        // 4 bytes
awburst = 2'b00;         // WRAP
awvalid = 0;

//////////////////////////////////////////////////
// WRITE DATA (4 beats)
//////////////////////////////////////////////////

#13
@(posedge clk);
wvalid = 1;
wdata  = $random;
wait(wready);
@(posedge clk)
wvalid = 0;

#17
@(posedge clk);
wvalid = 1;
wdata  = $random;
wait(wready);
@(posedge clk)
wvalid = 0;

#3
@(posedge clk);
wvalid = 1;
wdata  = $random;
wait(wready);
@(posedge clk)
wvalid = 0;

#14
@(posedge clk);
wvalid = 1;
wdata  = $random;
wlast  = 1;

@(posedge clk);

wvalid = 0;
wlast  = 0;

//////////////////////////////////////////////////
// WRITE RESPONSE
//////////////////////////////////////////////////

bready = 1;
wait(bvalid);
@(posedge clk);
bready = 0;

//////////////////////////////////////////////////
// READ ADDRESS (WRAP BURST)
//////////////////////////////////////////////////

@(posedge clk);
araddr  = 32'b00011100;
arlen   = 3;
arsize  = 3'b000;
arburst = 2'b10;  // WRAP
arvalid = 1;

wait(arready);
@(posedge clk);
araddr  = 32'b00000000;
arlen   = 0;
arsize  = 3'b000;
arburst = 2'b00;  // WRAP
arvalid = 0;


//////////////////////////////////////////////////
// READ DATA
//////////////////////////////////////////////////

@(posedge clk);
rready = 1;
wait(rlast);
@(posedge clk);
rready = 0;

#50;
$stop;

end
endmodule