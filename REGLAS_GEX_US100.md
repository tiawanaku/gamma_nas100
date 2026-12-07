# Reglas GEX para US100Cash (CFD) usando datos del Nasdaq

> Extraído de la guía "GEX Explained – 6 Gamma Levels" y ampliado con criterio de ejecución.
> No es asesoría financiera.

## 0. Conceptos base

| Término | Qué es | Qué hacen los dealers |
|---|---|---|
| **GEX (Gamma Exposure)** | Gamma neta de los market makers por strike (barras verdes = gamma positiva/calls, rojas = gamma negativa/puts) | Determina si frenan o aceleran el precio |
| **Zero Gamma / Gamma Flip** | Precio donde la GEX total cambia de signo | Línea de cambio de régimen |
| **Call Wall** | Strike con la barra verde más grande | Techo / resistencia |
| **Put Wall** | Strike con la barra roja más grande | Piso / soporte |

- **Gamma positiva** → dealers compran caídas y venden subidas → **amortiguan** la volatilidad.
- **Gamma negativa** → dealers venden caídas y compran subidas → **amplifican** la volatilidad.

## 1. Traducir niveles a US100Cash

Los niveles GEX vienen de opciones sobre **NDX / QQQ / NQ**. El CFD no cotiza al mismo precio:

1. Si el dato viene de **QQQ**: `nivel_NDX ≈ nivel_QQQ × ratio` (ratio = NDX / QQQ del momento, ~41).
2. Si el dato viene de **NQ (futuros)**: `offset = precio_NQ − precio_US100Cash` (medido en el mismo instante).
   `nivel_US100 = nivel_NQ − offset`.
3. Recalcular el offset **cada día** (cambia con tasas/dividendos y en el roll trimestral de NQ).
4. Tratar cada nivel como **zona de ±10–20 puntos**, no como línea exacta.

## 2. Las 6 reglas

### Regla 1 — Gamma positiva (precio ENCIMA de Zero Gamma)
- Régimen: **rango / chop, volatilidad baja**.
- Estrategia: **fade de extremos** (vender arriba, comprar abajo). Nada de perseguir rupturas.
- Setup típico: **LONG en el retesteo de Zero Gamma desde arriba** (actúa como soporte).
- Objetivo: zona media o Call Wall.

### Regla 2 — Gamma negativa (precio DEBAJO de Zero Gamma)
- Régimen: **caos / tendencia, movimientos grandes**.
- Estrategia: **seguir la tendencia. NO hacer fade.**
- Setup típico: **SHORT en el rebote fallido** (lower high) bajo Zero Gamma.
- Objetivo: Put Wall o extensión.

### Regla 3 — Call Wall = Techo
- Primer toque al Call Wall: **tomar ganancias de largos** o **SHORT (fade)**.
- Objetivo: **Zero Gamma**.
- Válido solo si no hay aceptación por encima (ver Regla 6).

### Regla 4 — Put Wall = Piso
- Primer toque al Put Wall: **LONG buscando rebote brusco** (cobertura de cortos + dealers recomprando).
- Objetivo: **rally de alivio hacia Zero Gamma**.
- Si el Put Wall se rompe con aceptación → aceleración bajista (no promediar).

### Regla 5 — Zero Gamma = Cambio de playbook
- **Encima = FADE. Debajo = TREND.**
- Pérdida de Zero Gamma desde arriba (cierre por debajo + retesteo fallido) → **FLIP SHORT**.
- Recuperación de Zero Gamma desde abajo → volver a modo fade / sesgo largo.

### Regla 6 — Gamma Squeeze (ruptura del Call Wall)
- Precio **rompe y se sostiene** encima del Call Wall → el techo se convierte en **nuevo piso**.
- Setup: **LONG en el retesteo** del antiguo Call Wall desde arriba.
- Objetivo: **subida explosiva** (dealers forzados a perseguir comprando).

## 3. Árbol de decisión rápido

```
¿Precio vs Zero Gamma?
├─ ENCIMA (gamma +) → modo FADE
│   ├─ En Call Wall, sin aceptación encima → SHORT / tomar ganancias → TP Zero Gamma
│   ├─ Rompe Call Wall y retestea como soporte → LONG (squeeze)
│   └─ Retroceso a Zero Gamma que sostiene → LONG
└─ DEBAJO (gamma −) → modo TREND
    ├─ Rebote débil bajo Zero Gamma → SHORT (no comprar caídas)
    ├─ Llega a Put Wall con rechazo claro → LONG táctico → TP Zero Gamma
    └─ Rompe Put Wall con aceptación → no comprar; seguir short
```

## 4. Reglas de ejecución (criterio de analista)

1. **Confirmación obligatoria**: no entrar al toque del nivel; esperar vela de rechazo (mecha + cierre) en 5m/15m.
2. **Aceptación vs. falsa ruptura**: ruptura válida = 2 cierres de 15m más allá del nivel **o** retesteo que sostiene.
3. **Stop**: al otro lado de la zona (+ buffer de spread del CFD). En gamma negativa usar stops más amplios y menos tamaño.
4. **Conflicto Put Wall vs. Regla 2**: el Put Wall está en territorio de gamma negativa → es el setup de menor probabilidad. Tamaño reducido y salida rápida en Zero Gamma.
5. **Call Wall: fade o squeeze** se decide por la aceptación, nunca por anticipación.
6. **Niveles dinámicos**: actualizar antes de la apertura (09:30 NY); el 0DTE mueve los niveles intradía.
7. **Días especiales** (CPI, FOMC, NFP, OPEX mensual/trimestral): los niveles pierden fiabilidad antes del evento; tras el OPEX los walls se “resetean”.
8. **Horario**: mayor fiabilidad en sesión regular NY (09:30–16:00). Fuera de horario, los niveles son referencia, no gatillo.

## 5. Resumen

| Nivel | Significado | Acción |
|---|---|---|
| Call Wall | Techo | Fade o squeeze (según aceptación) |
| Zero Gamma | Línea de régimen | Encima = chop/fade · Debajo = caos/trend |
| Put Wall | Piso | Rebote brusco (con confirmación) |

## 6. Lecciones aprendidas
- **07-dic-2026:** en los primeros 15–30 minutos la vista **VOLUME** tiene muy pocos contratos y puede dar walls engañosos. Comparar siempre con la vista **OPEN INTEREST**. Si se contradicen, manda la de mayor magnitud de gamma y se reduce el tamaño de la posición.
- El spot de pre-market puede estar desactualizado: medir el offset del CFD solo con datos en vivo (después de las 09:30).

## 7. Volume vs Open Interest (Unusual Whales)
- **OI GEX:** posiciones abiertas al inicio del día (la OCC actualiza el OI una vez por noche). Es el posicionamiento heredado. Durante el día solo cambia porque la gamma de cada contrato varía con el precio y el tiempo.
- **Volume GEX:** gamma de los contratos negociados hoy (flujo intradía). Crece durante la sesión. No distingue apertura de cierre.
- **Lectura combinada:**
  - Los dos con el mismo signo → régimen claro.
  - Volume opuesto y de mayor magnitud que OI → el flujo del día neutraliza el régimen heredado. Esperar menos tendencia y más rango entre nodos; reducir tamaño.
- Confirmar con el movimiento implícito: si se reduce durante la sesión, la volatilidad se está comprimiendo.
- El 0DTE concentra la gamma en los strikes cercanos al spot a medida que avanza el día (los nodos crecen por la tarde).
