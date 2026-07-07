import oscP5.*;
import netP5.*;

OscP5 oscP5;
NetAddress resolumeAddress;

int totalSteps = 16;  
int totalSlices = 8;  
int currentStep = 0;

boolean[][] sequencer = new boolean[8][16];

int lastTimeCheck = 0;
float bpm = 120.0;     
float interval;        

void setup() {
  size(900, 550);      
  frameRate(60);       
  
  interval = (60.0 / bpm) * 1000.0 / 4.0;
  lastTimeCheck = millis();
  
  oscP5 = new OscP5(this, 12000);
  resolumeAddress = new NetAddress("127.0.0.1", 7000);
}

void draw() {
  background(20, 26, 35); 
  
  fill(32, 43, 58);
  noStroke();
  rect(0, 0, width, 60);
  
  fill(0, 180, 255);
  textSize(20);
  text("NAKODA CHASER CONTROLLER v1.0", 20, 35); 
  
  fill(45, 58, 77);
  rect(width - 180, 15, 160, 30, 5);
  fill(255);
  textSize(14);
  text("SPEED: " + int(bpm) + " BPM", width - 130, 35);
  
  int gridStartX = 40;
  int gridStartY = 100;
  int totalGridWidth = width - 80;
  int totalGridHeight = height - 160;
  
  int boxWidth = totalGridWidth / totalSteps;
  int boxHeight = totalGridHeight / totalSlices;
  
  if (millis() - lastTimeCheck >= interval) {
    currentStep = (currentStep + 1) % totalSteps;
    lastTimeCheck = millis();
    triggerResolume(); 
  }
  
  for (int s = 0; s < totalSlices; s++) {
    fill(130, 145, 165);
    textSize(12);
    text("SLICE " + (s + 1), gridStartX - 35, gridStartY + (s * boxHeight) + (boxHeight/2));
    
    for (int t = 0; t < totalSteps; t++) {
      int x = gridStartX + (t * boxWidth);
      int y = gridStartY + (s * boxHeight);
      
      if (t == currentStep) {
        fill(255, 140, 0);       
      } else if (sequencer[s][t]) {
        fill(0, 162, 232);       
      } else {
        fill(35, 45, 59);        
      }
      
      stroke(20, 26, 35);        
      strokeWeight(2);
      rect(x, y, boxWidth - 2, boxHeight - 2, 4); 
    }
  }
}

void triggerResolume() {
  for (int s = 0; s < totalSlices; s++) {
    OscMessage msg = new OscMessage("/composition/advancedoutput/slices/" + (s + 1) + "/opacity");
    if (sequencer[s][currentStep]) {
      msg.add(1.0); 
    } else {
      msg.add(0.0); 
    }
    oscP5.send(msg, resolumeAddress);
  }
}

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
      
      if (mouseX >= x && mouseX <= x + boxWidth && mouseY >= y && mouseY <= y + boxHeight) {
        sequencer[s][t] = !sequencer[s][t]; 
      }
    }
  }
}
