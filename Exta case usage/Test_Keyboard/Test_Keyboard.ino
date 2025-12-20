#include <BleKeyboard.h>

BleKeyboard bleKeyboard("Glove Keyboard", "RobotGlove", 100);

// ====== FLEX SENSOR PINS (correct order) ======
const int pinkyPin = A0;   // flex 0
const int ringPin  = A1;   // flex 1
const int middlePin = A2;  // flex 2
const int indexPin = A3;   // flex 3
const int thumbPin = A4;   // flex 4 (scroll)

// ====== CALIBRATION VALUES IN SAME ORDER ======
float minVal[5] = {2800, 2000, 2000, 2000, 2600};
float maxVal[5] = {3200, 3000, 2700, 3000, 3200};

// ====== PROCESSING-LIKE VARIABLES ======
float rawVal[5];
float targetAngle[5];
float smoothed[5];
float smoothing = 0.08;

// ====== TYPING STATE ======
int scroll = 1;
bool thumbWasBent = false;

// ====== LETTER TABLE (scroll 1–7, index→pinky) ======
char mapTable[7][4] = {
  {'E','T','A','O'}, 
  {'I','N','S','R'},
  {'H','L','D','C'},
  {'U','M','F','P'},
  {'G','W','Y','B'},
  {'V','K','X','J'},
  {'Q','Z',',','.'}
};

// ====== FUNCTIONS ======
float mapAndLimit(float val, float inMin, float inMax) {
  if (val < inMin) val = inMin;
  if (val > inMax) val = inMax;
  float m = (val - inMin) / (inMax - inMin);
  if (m < 0) m = 0;
  if (m > 1) m = 1;
  return m;
}

// smoothed bend threshold
bool bent(int i) {
  return smoothed[i] > 0.5;
}

void setup() {
  Serial.begin(115200);
  bleKeyboard.begin();
  for (int i = 0; i < 5; i++) smoothed[i] = 0;
}

void loop() {
  if (!bleKeyboard.isConnected()) return;

  // ====== READ RAW FLEX VALUES IN CORRECT ORDER ======
  rawVal[0] = analogRead(pinkyPin);
  rawVal[1] = analogRead(ringPin);
  rawVal[2] = analogRead(middlePin);
  rawVal[3] = analogRead(indexPin);
  rawVal[4] = analogRead(thumbPin);

  // ====== MAP 0–1 ======
  for (int i = 0; i < 5; i++)
    targetAngle[i] = mapAndLimit(rawVal[i], minVal[i], maxVal[i]);

  // ====== SMOOTH ======
  for (int i = 0; i < 5; i++)
    smoothed[i] += (targetAngle[i] - smoothed[i]) * smoothing;

  // ====== BEND STATES ======
  bool pinkyBent  = bent(0);
  bool ringBent   = bent(1);
  bool middleBent = bent(2);
  bool indexBent  = bent(3);
  bool thumbBent  = bent(4);

  // ====== BACKSPACE (Thumb + Index) ======
  if (thumbBent && indexBent && !middleBent && !ringBent && !pinkyBent) {
    bleKeyboard.write(KEY_BACKSPACE);
    delay(300);
    return;
  }

  // ====== SCROLL WHEEL (Thumb alone) ======
  if (thumbBent && !thumbWasBent &&
      !indexBent && !middleBent && !ringBent && !pinkyBent) {
    scroll++;
    if (scroll > 7) scroll = 1;
  }
  thumbWasBent = thumbBent;

  // ====== SPACE (all 5 bent) ======
  if (thumbBent && indexBent && middleBent && ringBent && pinkyBent) {
    bleKeyboard.write(' ');
    delay(300);
    return;
  }

  // ====== LETTER INPUT (index→pinky) ======
  int fingerIndex = -1;

  if (indexBent)  fingerIndex = 0;
  if (middleBent) fingerIndex = 1;
  if (ringBent)   fingerIndex = 2;
  if (pinkyBent)  fingerIndex = 3;

  if (fingerIndex != -1) {
    char outputChar = mapTable[scroll - 1][fingerIndex];
    bleKeyboard.write(outputChar);
    delay(300);
  }
}
