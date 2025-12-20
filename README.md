# Finger Tracking Glove

## Project Overview
This project explores how natural finger movements can be accurately captured and mapped to digital systems. Using Flex Sensors integrated into a wearable glove, the system measures the degree of finger bending. An ESP32 microcontroller processes this analog data and transmits it to a host computer for real-time 3D visualization.

---

## How It Works
1. **Detection**: Flex sensors change resistance as fingers bend, creating variable voltage levels.
2. **Processing**: The ESP32 reads these analog values and converts them into digital data.
3. **Transmission**: Data is streamed via Serial communication to a connected device.
4. **Application**: Software interprets the data to control a digital interface or 3D model.

---

## Technical Specifications

### Hardware
* **Microcontroller**: ESP32 Featherboard (HUZZAH32)
* **Sensors**: 5x Flex sensors
* **Power**: 1000mAh LiPo battery
* **Circuitry**: 10k Ω Resistors and 600V rated wiring
* **Base**: Wearable textile glove

### Software
* **Firmware**: Arduino IDE
* **Visualization**: Processing (Java-based)

---

## Repository Structure
* `GloveCode.ino`: Firmware for calibration and sensor testing.
* `Visualizer.pde`: Processing script for 3D hand visualization.
* `/Extra Case Usage`: Documentation for experimental implementations.

---

## Building and Assembly



### Pin Mapping Table
| Finger | ESP32 Analog Pin | Resistor Value |
| :--- | :--- | :--- |
| Thumb | A0 (GPIO 26) | 10k Ω |
| Index | A1 (GPIO 25) | 10k Ω |
| Middle | A2 (GPIO 34) | 10k Ω |
| Ring | A3 (GPIO 39) | 10k Ω |
| Pinky | A4 (GPIO 36) | 10k Ω |

### Wiring Logic
* **Sensor Inputs**: Flex sensors are configured in a voltage divider circuit, connected to pins **A0-A4** on the ESP32.
* **Power Management**: The Featherboard is powered by the 1000mAh battery via the JST pin.
* **Charging**: The onboard charging circuit allows the battery to be recharged directly via the USB cable.

---

## Usage Instructions

1. **Clone the Repository**: Download the project files to your local machine.
2. **Initial Calibration**: 
    * Open `GloveCode.ino` in the Arduino IDE.
    * Upload the code and open the Serial Monitor.
    * Record the sensor values for each finger in two positions: **completely straight** and **fully bent**.
3. **Configure Visualizer**:
    * Open `Visualizer.pde` in the Processing environment.
    * Locate the calibration code block.
    * Update the `minVal` array with your "straight finger" values and the `maxVal` array with your "bent finger" values.

```java
// Calibration (tweak these based on your serial readings)
float[] minVal = {2800, 2000, 2000, 2000, 2600};
float[] maxVal = {3200, 3000, 2700, 3000, 3200};

```

- Credit to BenTommyE for developing the 3D hand for processing
https://github.com/BenTommyE/3D_Hand