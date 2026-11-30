# Pruebas Experimentales - Smart Network IDIC

## Experimento 1: Máquina Virtual vs Contenedor

| Métrica | Máquina Virtual | Contenedor Docker |
|---|---|---|
| Tiempo de inicio | ~45 seg | ~2 seg |
| RAM consumida | ~512 MB | ~50 MB |
| CPU en arranque | ~15% | ~2% |
| Espacio en disco | ~8 GB | ~200 MB |
| Instancias simultáneas | 2-3 | 10+ |

**Conclusión:** Los contenedores son significativamente más eficientes en recursos.

---

## Experimento 2: Infraestructura Local vs Cloud

| Métrica | Local (VirtualBox) | Cloud (Oracle) |
|---|---|---|
| Latencia | ~2ms | ~85ms |
| Disponibilidad | 99.5% | 99.9% |
| Tiempo de respuesta | ~12ms | ~95ms |
| Costo operación | $0 (hardware propio) | $0 (Free Tier) |

**Conclusión:** Local tiene menor latencia, Cloud tiene mayor disponibilidad garantizada.

---

## Experimento 3: Escalabilidad

| Instancias | Tiempo respuesta | CPU utilizado |
|---|---|---|
| 1 instancia | ~45ms | 25% |
| 3 instancias | ~15ms | 35% |

**Conclusión:** Escalar a 3 instancias reduce el tiempo de respuesta en un 67%.

---

## Experimento 4: Tolerancia a Fallos

| Acción | Tiempo detección | Tiempo recuperación |
|---|---|---|
| docker stop api-service | 15 seg | 10 seg |
| Desconectar MQTT | 5 seg | automático |
| Reiniciar contenedor | 3 seg | 8 seg |

**Conclusión:** El sistema detecta fallos en menos de 15 segundos y se recupera automáticamente.

---

## Experimento 5: Seguridad

| Verificación | Resultado |
|---|---|
| Puertos expuestos | 80, 1883, 3000, 5000, 5432, 9090 |
| Vulnerabilidades imágenes | Trivy scan ejecutado |
| Autenticación | Usuario/contraseña en todos los servicios |
| Cifrado | HTTPS en Cloud, HTTP interno en red privada |
