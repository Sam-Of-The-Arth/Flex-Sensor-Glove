// Streams 5 flex sensor readings (A0–A4) for Processing.

const int flexPins[5] = {A0, A1, A2, A3, A4};
bool running = false;
unsigned long startTime;

void setup() {
  Serial.begin(115200);
  while (!Serial);
  Serial.println("=== Flex Sensor Streamer Ready (ESP32 Safe) ===");
  Serial.println("Auto-starting in 3 seconds...");
  startTime = millis();
}

void loop() {
  // Automatically start after 3 seconds
  if (!running && millis() - startTime >= 3000) {
    running = true;
    Serial.println("Auto-starting data stream...");
  }

  if (running) {
    // Print labeled values for debugging
    for (int i = 0; i < 5; i++) {
      int val = analogRead(flexPins[i]);
      Serial.print("A");
      Serial.print(i);
      Serial.print(": ");
      Serial.print(val);
      if (i < 4) Serial.print(" | ");
    }
    Serial.println();
    
    // Also print comma-separated for Processing
    for (int i = 0; i < 5; i++) {
      int val = analogRead(flexPins[i]);
      Serial.print(val);
      if (i < 4) Serial.print(",");
    }
    Serial.println();
    
    delay(50);
  } else {
    delay(50);
  }
}