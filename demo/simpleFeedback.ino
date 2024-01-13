
union{
    byte byteVal[4];
    unsigned long ulongVal;
}uLongVal;

void setup() {
  // put your setup code here, to run once:
    digitalWrite(LED_BUILTIN , LOW); // Allumage de la LED : état haut = HIGH

    Serial.begin(1000000); 
  while (!Serial);
    Serial.write("Arduino Ready");
    
    
    digitalWrite(LED_BUILTIN , HIGH); // Allumage de la LED : état haut = HIGH
}

void loop() {
  // put your main code here, to run repeatedly:
  int8_t i;
  uint8_t data;
  //digitalWrite(LED_BUILTIN , LOW); // Allumage de la LED : état haut = HIGH

  while (Serial.available()<1)
  {
  }
  data=Serial.read();
  Serial.write(data);
}
