import processing.serial.*;
import peasy.*;
Serial myPort;
PeasyCam cam;

// Finger arrays
float[] fingerJoynt1 = new float[5];
float[] fingerJoynt2and3 = new float[5];
float[] targetAngle = new float[5];
float[] rawVal = new float[5];

// Calibration (tweak these based on your serial readings)
float[] minVal = {2800, 2000, 2000, 2000, 2600};
float[] maxVal = {3200, 3000, 2700, 3000, 3200};

// Controls how smooth movement is (lower = smoother)
float smoothing = 0.08;

void setup() {
  size(1000, 800, P3D);
  println(Serial.list());
  
  // Initialize PeasyCam
  cam = new PeasyCam(this, 500);
  cam.setMinimumDistance(100);
  cam.setMaximumDistance(1500);
  
  // Initialize serial
  try {
    myPort = new Serial(this, Serial.list()[0], 115200); // change index if needed
    myPort.clear();
    println("Connected to " + Serial.list()[0]);
  } catch (Exception e) {
    println("Could not open serial port. Close Arduino Serial Monitor and restart Processing.");
  }
  
  // Initialize finger positions
  for (int i = 0; i < 5; i++) {
    fingerJoynt1[i] = 0;
    fingerJoynt2and3[i] = 0;
    targetAngle[i] = 0;
  }
  
  println("=== 3D Flex Hand with PeasyCam Ready ===");
  println("→ Click & drag to rotate | Scroll to zoom | Right-click to pan");
}

void draw() {
  background(15);
  lights();
  ambientLight(60, 60, 60);
  directionalLight(255, 255, 255, -0.2, 0.3, -1);
  
  // Read serial data
  if (myPort != null && myPort.available() > 0) {
    String line = myPort.readStringUntil('\n');
    if (line != null) handleSerial(line.trim());
  }
  
  // Smoothly interpolate toward target values
  for (int i = 0; i < 5; i++) {
    fingerJoynt1[i] += (targetAngle[i] - fingerJoynt1[i]) * smoothing;
    fingerJoynt2and3[i] += (targetAngle[i] - fingerJoynt2and3[i]) * smoothing;
  }
  
  drawHand();
}

// --- SERIAL HANDLER ---
void handleSerial(String line) {
  // Skip labeled lines (A0: format) and header lines
  if (line.startsWith("===") || line.length() == 0 || line.contains("boot") || line.contains("A0:")) return;
  
  String[] parts = splitTokens(line, ", \t");
  if (parts.length < 5) return;
  
  for (int i = 0; i < 5; i++) {
    rawVal[i] = float(parts[i]);
    targetAngle[i] = mapAndLimit(rawVal[i], minVal[i], maxVal[i], 0.0, 1.0);
  }
  
  // DETAILED DEBUG FOR PINKY (INDEX 0)
  println("╔══════ PINKY DEBUG ══════");
  println("║ Raw A0: " + nf(rawVal[0], 4, 0));
  println("║ Min/Max range: [" + minVal[0] + " - " + maxVal[0] + "]");
  println("║ Mapped angle: " + nf(targetAngle[0], 1, 3));
  println("║ Current visual: " + nf(fingerJoynt1[0], 1, 3));
  println("╚════════════════════════");
  
  println("Other fingers raw: " + nf(rawVal[1], 4, 0) + ", " + nf(rawVal[2], 4, 0) + ", " + nf(rawVal[3], 4, 0) + ", " + nf(rawVal[4], 4, 0));
  println("Other mapped: " + nf(targetAngle[1], 1, 2) + ", " + nf(targetAngle[2], 1, 2) + ", " + nf(targetAngle[3], 1, 2) + ", " + nf(targetAngle[4], 1, 2));
  println("--------------------------------------------------");
}

float mapAndLimit(float val, float inMin, float inMax, float outMin, float outMax) {
  val = constrain(val, inMin, inMax);
  float mapped = map(val, inMin, inMax, outMin, outMax);
  return constrain(mapped, outMin, outMax);
}

// --- 3D HAND MODEL ---
void drawHand() {
  pushMatrix();
  fill(#D69A50);
  rotateZ(PI/2.0);
  box(60, 10, 50); // palm
  
  // Finger positions (index to pinky)
  float[] zOffsets = {20, 7, -7, -20};
  for (int i = 0; i < 4; i++) {
    pushMatrix();
    translate(30, 0, zOffsets[i]);
    drawFinger(fingerJoynt1[i], fingerJoynt2and3[i], 13 + i*2, 12 + i*2);
    popMatrix();
  }
  
  // Thumb (now uses index 4 from the 5th sensor)
  pushMatrix();
  translate(-55, 0, -7);
  rotateY(1.83);
  drawFinger(fingerJoynt1[4], fingerJoynt2and3[4], 30, 15);
  popMatrix();
  
  popMatrix();
}

void drawFinger(float joint1, float joint2, int len1, int len2) {
  pushMatrix();
  rotateZ(joint1);
  fill(#D69A50);
  sphere(6);
  translate(len1/2, 0, 0);
  box(len1, 10, 10);
  translate(len1/2, 0, 0);
  rotateZ(joint2);
  sphere(6);
  translate(len2/2, 0, 0);
  box(len2, 10, 10);
  popMatrix();
}
