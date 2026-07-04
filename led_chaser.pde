import oscP5.*;
import netP5.*;

OscP5 oscP5;
NetAddress resolumeAddress;

// Matrix Configurations
int totalSteps = 16;  // Horizontal Time Steps (Neeche wale blue boxes)
int totalSlices = 8;  // Kitne slices/fixtures control karne hain (8 Layers)
int currentStep = 0;

// Grid matrix state (On/Off)
boolean[][] sequencer = new boolean[totalSlices][totalSteps];

// Timing & BPM Control Variables
int lastTimeCheck = 0;
float bpm = 120.0;     // Default BPM Speed
float interval;        // Har step ke beech ka time millisecond me

void setup() {
  size(900, 550);      // Softwares jaisa wide aspect ratio display
  frameRate(60);       // Smooth UI rendering ke liye 60 FPS
  
  // Har beat ka time calculate karne ka formula: (60 / BPM) * 1000 / 4 (for 1/4 notes)
  interval = (60.0 / bpm) * 1000.0 / 4.0;
  lastTimeCheck = millis();
  
  // Resolume Loopback Connection Setup (Port: 7000)
  oscP5 = new OscP5(this, 12000);
  resolumeAddress = new NetAddress("127.0.0.1", 7000);
}

void draw() {
  background(20, 26, 35); // Original Chaser software jaisa premium dark background
  
  // Header / Title Bar
  fill(32, 43, 58);
  noStroke();
  rect(0, 0, width, 60);
  
  fill(0, 180, 255);
  textSize(20);
  textAlign(LEFT, CENTER);
  text("NAKODA CHASER CONTROLLER v1.0", 20, 30); // Custom branded name
  
  // BPM Speed Display Box
  fill(45, 58, 77);
  rect(width - 180, 15, 160, 30, 5);
  fill(255);
  textSize(14);
  textAlign(CENTER, CENTER);
  text("SPEED: " + int(bpm) + " BPM", width - 100, 30);
  
  // Grid Layout Dimensions
  int gridStartX = 40;
  int gridStartY = 100;
  int totalGridWidth = width - 80;
  int totalGridHeight = height - 160;
  
  int boxWidth = totalGridWidth / totalSteps;
  int boxHeight = totalGridHeight / totalSlices;
  
  // --- SEQUENCER TIMING ENGINE ---
  if (millis() - lastTimeCheck >= interval) {
    currentStep = (currentStep + 1) % totalSteps;
    lastTimeCheck = millis();
    triggerResolume(); // Slices ko real-time data push karega
  }
  
  // --- GRAPHICAL UI IN-GRID DRAWING ---
  for (int s = 0; s < totalSlices; s++) {
    // Left side panel labels for Slices
    fill(130, 145, 165);
    textSize(12);
    textAlign(RIGHT, CENTER);
    text("SLICE " + (s + 1) + " ➔ ", gridStartX - 5, gridStartY + (s * boxHeight) + (boxHeight/2));
    
    for (int t = 0; t < totalSteps; t++) {
      int x = gridStartX + (t * boxWidth);
      int y = gridStartY + (s * boxHeight);
      
      // Box Coloring Scheme according to states
      if (t == currentStep) {
        fill(255, 140, 0);       // Running trigger indicator (Active Orange Line)
      } else if (sequencer[s][t]) {
        fill(0, 162, 232);       // Saved active steps (Neon Blue Blocks)
      } else {
        fill(35, 45, 59);        // Empty/Off steps background
      }
      
      stroke(20, 26, 35);        // Grid borders matching background
      strokeWeight(2);
      rect(x, y, boxWidth - 2, boxHeight - 2, 4); // Curved blocks for clean look
    }
  }
}

// --- RESOLUME OSC TRANSMITTER ENGINE ---
void triggerResolume() {
  for (int s = 0; s < totalSlices; s++) {
    OscMessage msg = new OscMessage("/composition/advancedoutput/slices/" + (s + 1) + "/opacity");
    
    if (sequencer[s][currentStep]) {
      msg.add(1.0); // Slice ki Opacity Full (Flash Light White on Stage)
    } else {
      msg.add(0.0); // Slice Off (Blackout State)
    }
    oscP5.send(msg, resolumeAddress);
  }
}

// --- MOUSE CLICK INTERACTION TO DRAW PATTERNS ---
void mousePressed() {
  int gridStartX = 40;
  int gridStartY = 100;
  int totalGridWidth = width - 80;
  int totalGridHeight = height - 160;
  
  int boxWidth = totalGridWidth / totalSteps;
  int boxHeight = totalGridHeight / totalSlices;
  
  for (int s = 0; s < totalSlices; s++) {
    for (int t = 0; t < totalSteps; t++) {
      int x = gridStartX + (t * boxWidth);
      int y = gridStartY + (s * boxHeight);
      
      // Check user click region inside matrix bounds
      if (mouseX >= x && mouseX <= x + boxWidth && mouseY >= y && mouseY <= y + boxHeight) {
        sequencer[s][t] = !sequencer[s][t]; // Click karne par box block toggles ON/OFF
      }
    }
  }
}
