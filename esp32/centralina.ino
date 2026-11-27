#include <WiFi.h>
#include <HTTPClient.h>
#include <WiFiClientSecure.h>
#include <NimBLEDevice.h>
#include "secrets.h"

const char* serverUrl = "https://chubby-jars-pull.loca.lt/api/posizioni/esp32";

const String TARGA_VEICOLO = "FC066RZ"; 

#define SERVICE_UUID        "12345678-1234-1234-1234-123456789abc"
#define CHARACTERISTIC_UUID "87654321-4321-4321-4321-cba987654321"

NimBLECharacteristic* caratteristica;

bool motoreAcceso = false;
double latitudine = 40.8518;
double longitudine = 14.2681;

unsigned long ultimoInvio = 0;
const long intervalloInvio = 10000; 

class MyCallbacks : public NimBLECharacteristicCallbacks {
  void onWrite(NimBLECharacteristic* pCharacteristic) {
    std::string rxValue = pCharacteristic->getValue();
    String valore = String(rxValue.c_str());

    if (valore.length() > 0) {
      if (valore == "UNLOCK") {
        motoreAcceso = true;
        pCharacteristic->setValue("MOTORE_ACCESO");
        pCharacteristic->notify();
      } else if (valore == "LOCK") {
        motoreAcceso = false;
        pCharacteristic->setValue("MOTORE_SPENTO");
        pCharacteristic->notify();
      }
    }
  }
};

void inviaStatoAlBackend() {
  if (WiFi.status() != WL_CONNECTED) {
    WiFi.reconnect();
    return;
  }

  if (motoreAcceso) {
    latitudine += 0.0001;
    longitudine += 0.0001;
  }

  WiFiClientSecure client;
  client.setInsecure();

  HTTPClient http;
  http.begin(client, serverUrl); // URL di localtunnel (es. https://...loca.lt/api/posizioni/esp32)
  http.setTimeout(15000);

  // Header necessari per Localtunnel e Spring Boot
  http.addHeader("Content-Type", "application/json");
  http.addHeader("Bypass-Tunnel-Reminder", "true"); 
  http.addHeader("User-Agent", "Mozilla/5.0 (ESP32)");

  char jsonBuffer[200];
  snprintf(jsonBuffer, sizeof(jsonBuffer), 
    "{\"targa\":\"%s\",\"latitudine\":%.6f,\"longitudine\":%.6f,\"motoreAcceso\":%s}",
    TARGA_VEICOLO.c_str(), 
    latitudine, 
    longitudine, 
    motoreAcceso ? "true" : "false"
  );

  String jsonPayload = String(jsonBuffer);

  Serial.print("[HTTP] Invio dati: ");
  Serial.println(jsonPayload);

  int httpCode = http.POST(jsonPayload);

  if (httpCode > 0) {
    Serial.printf("[HTTP] Risposta server: %d\n", httpCode);
  } else {
    Serial.printf("[HTTP] Errore connessione: %s\n", http.errorToString(httpCode).c_str());
  }

  http.end();
}

void setup() {
  Serial.begin(115200);
  delay(1000);

  WiFi.begin(ssid, password); 
  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }
  Serial.println("\nWi-Fi Connesso!");

  NimBLEDevice::init("ESP32-Centralina");
  NimBLEServer* server = NimBLEDevice::createServer();
  NimBLEService* service = server->createService(SERVICE_UUID);

  caratteristica = service->createCharacteristic(
    CHARACTERISTIC_UUID,
    NIMBLE_PROPERTY::READ | NIMBLE_PROPERTY::WRITE | NIMBLE_PROPERTY::NOTIFY
  );

  caratteristica->setCallbacks(new MyCallbacks());
  caratteristica->setValue("ESP32 OK");

  service->start();

  NimBLEAdvertising* advertising = NimBLEDevice::getAdvertising();
  advertising->addServiceUUID(SERVICE_UUID);
  NimBLEDevice::startAdvertising();
}

void loop() {
  unsigned long oraAttuale = millis();
  if (oraAttuale - ultimoInvio >= intervalloInvio) {
    ultimoInvio = oraAttuale;
    inviaStatoAlBackend();
  }
}