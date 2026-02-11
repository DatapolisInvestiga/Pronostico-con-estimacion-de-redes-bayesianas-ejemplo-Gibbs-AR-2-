# Predicción de Inflación mediante Métodos Bayesianos

Repositorio con modelos econométricos para la predicción de inflación usando métodos bayesianos en MATLAB.

## 📋 Descripción

Este proyecto contiene implementaciones de modelos AR (AutoRegresivos) con métodos de estimación bayesianos usando Gibbs Sampling. Los modelos incluyen:

- **Modelo AR(2)**: Modelo autoregresivo de orden 2 para series de inflación
- **Modelo AR(2) con errores AR(1)**: Extensión que permite autocorrelación en los errores

## 📁 Estructura del Proyecto

```
Pruebas_BoE/
├── CHAPTER1/
│   ├── Estimaci-inf.m              # Script principal de estimación
│   ├── Ejemplo_peruano.mlx         # Ejemplo con datos peruanos
│   ├── infla_per.mlx               # Análisis de inflación peruana
│   ├── example1.m - example6.m     # Ejemplos adicionales
│   ├── data/
│   │   └── inflacion.xlsx          # Datos de inflación
│   └── functions/
│       ├── lag0.m                  # Función para crear rezagos
│       ├── stability.m             # Verificación de estabilidad
│       ├── spectrum.m              # Análisis espectral
│       ├── HPFILTER.M              # Filtro Hodrick-Prescott
│       └── [otras funciones...]    # Utilidades adicionales
└── README.md                        # Este archivo
```

## 🔧 Requisitos

### Software Principal
- **MATLAB** R2016b o posterior
  - Se recomienda R2020a o más reciente para mejor rendimiento

### Toolboxes Necesarios
| Toolbox | Uso | Requerido |
|---------|-----|----------|
| **Statistics and Machine Learning** | `prctile()`, `histogram()` | ✅ Sí |
| **Econometrics Toolbox** | Modelos avanzados AR/ARMA | ⚠️ Opcional |

### Requisitos Mínimos del Sistema
- **RAM**: 2 GB mínimo (4 GB recomendado)
- **Espacio en disco**: 500 MB
- **SO**: Windows, macOS o Linux

### Dependencias de Datos
- Archivo Excel: `data/inflacion.xlsx` o `data/inflation.xls`
- Formato: Columna con variable `Inflacion` (datos numéricos)
- Datos históricos en formato time series (mensual o trimestral)

### Verificar Toolbox Instalado

```matlab
% En la consola de MATLAB
ver Statistics

% Alternativa (lista todas las licencias)
ver
```

Si no aparece, necesitas:
1. Licencia de MATLAB con el Toolbox activado
2. O usar MATLAB Online (gratis con límites)
3. O reemplazar funciones con equivalentes de MATLAB base

## 📊 Uso

### Instalación Inicial

1. **Verificar instalación de MATLAB**:
   - Abre MATLAB y verifica que `Statistics and Machine Learning Toolbox` esté disponible
   - En MATLAB: `ver` muestra las licencias activas

2. **Configurar ruta del proyecto**:
   ```matlab
   cd C:\Users\LUZ\Downloads\Pruebas_BoE\CHAPTER1
   addpath('functions')  % Agrega funciones al path
   ```

3. **Validar datos**:
   ```matlab
   Tdata = readtable('data/inflacion.xlsx');
   disp(head(Tdata))  % Ver primeras filas
   ```

### 1. Estimación Básica del Modelo AR(2)

```matlab
% Cargar datos
Tdata = readtable('data/inflacion.xlsx');
Y = Tdata.Inflacion;

% Configurar y ejecutar Gibbs Sampling
reps = 5000;      % Número total de iteraciones
burn = 4000;      % Iteraciones de calentamiento

% El script genera:
% - outB: Draws de coeficientes
% - outS: Draws de varianza
% - outY: Predicciones fuera de muestra
```

### 2. Predicción de Inflación

El script realiza predicciones para 14 períodos adelante:

```matlab
% Predicción desde la muestra
yhat(1:2) = Y(end-1:end);  % Condiciones iniciales

% Forecasting recursivo
for h = 3:14
    yhat(h) = [1 yhat(h-1) yhat(h-2)]*B + sqrt(sigma2)*randn;
end
```

## 📈 Salidas Principales

1. **Histogramas de Distribuciones Posteriores**:
   - Coeficientes α, β₁, β₂
   - Varianza σ²

2. **Estadísticas Resumidas**:
   - Media posterior: `MB`, `MS`
   - Intervalos de credibilidad 5%-95%: `EB`, `ES`

3. **Predicciones**: Series ajustadas y pronósticos fuera de muestra

## 🔬 Metodología

### Gibbs Sampling
El algoritmo implementa un muestreo de Gibbs para estimar el modelo bayesiano:

**Paso 1**: Actualizar β
$$\beta | \sigma^2, Y \sim N(M^*, V^*)$$

**Paso 2**: Actualizar σ²
$$\sigma^2 | \beta, Y \sim IG\left(\frac{T_0 + T}{2}, \frac{D_0 + \text{SS}}{2}\right)$$

donde SS es la suma de cuadrados de residuos.

### Restricciones de Estabilidad
Se impone que las raíces características satisfagan $|\lambda| < 1$:

```matlab
A = [B(2) B(3); 1 0];
if max(abs(eig(A))) < 1
    % Modelo es estable
end
```

## 📝 Datos

El archivo `data/inflacion.xlsx` contiene:
- **Variable**: Inflación (variación porcentual)
- **Frecuencia**: Mensual o trimestral (según fuente)
- **Origen**: Datos peruanos (véase `Ejemplo_peruano.mlx`)

## 📊 Visualización

Los resultados se visualizan en una figura 2×2:

```
┌──────────────────┬──────────────────┐
│   Histograma α   │   Histograma β₁  │
├──────────────────┼──────────────────┤
│   Histograma β₂  │   Histograma σ²  │
└──────────────────┴──────────────────┘
```

## 🎯 Ejemplos Incluidos

| Archivo | Descripción |
|---------|------------|
| `example1.m` - `example6.m` | Scripts de demostración |
| `Ejemplo_peruano.mlx` | Análisis completo para Perú |
| `infla_per.mlx` | Visualización de inflación peruana |

## ⚙️ Funciones Auxiliares

### Funciones Principales Utilizadas

| Función | Archivo | Descripción | Parámetros |
|---------|---------|------------|-----------|
| `lag0()` | `lag0.m` | Crea matriz de rezagos con ceros al inicio | `(x, p)` → matriz con `p` rezagos |
| `stability()` | `stability.m` | Verifica estabilidad de raíces características | `(beta, n, l)` → 1 si estable |
| `IG()` | `IG.M` | Genera draws de distribución Gamma Inversa | `(v0, d0, x)` → muestra IG |
| `spectrum()` | `spectrum.m` | Análisis espectral de series | `(y, freq)` → densidad espectral |

### Funciones de Utilidad

| Función | Descripción |
|---------|------------|
| `HPFILTER.M` | Filtro Hodrick-Prescott para detrending |
| `LOGLIK.M` | Cálculo de log-verosimilitud |
| `PLOTX1.M`, `PLOTX2.M`, `PLOTX6.M` | Funciones de graficación |
| `CPRINTF.M` | Impresión formateada en consola |
| `rmean()`, `rmean1()` | Cálculo de medias recursivas |
| `rows()`, `cols()` | Dimensiones de matrices |
| `EXTRACT.M` | Extracción de variables |
| `standardise.m` | Estandarización de variables |
| `matrix2latex2.m`, `matrix2latex3.m` | Exportación de matrices a LaTeX |

### Funciones Especializadas

- `GETQR.M` - Descomposición QR
- `cholx.m` - Descomposición de Cholesky extendida
- `IRFSIM.M` - Simulación de funciones impulso-respuesta
- `iwpQ.m` - Distribución Wishart inversa
- `LPDFIG.M` - Log-PDF Gamma Inversa
- `LPDFNORM.M` - Log-PDF Normal
- `mlikols.m` - Máxima verosimilitud OLS
- `VEC.M` - Vectorización de matrices
- `LEAD0.M` - Operador de adelanto (opuesto a lag0)

## 📖 Referencias

- Gibbs Sampling para modelos AR bayesianos
- Hodrick-Prescott Filter para detrending
- Modelos ARMA con métodos bayesianos

## 💡 Notas

- Algunos archivos están en mayúsculas (.ASV, .M) para compatibilidad
- Los archivos .mlx requieren MATLAB para visualización completa
- Los datos se encuentran en `CHAPTER1/data/`

## 👤 Autor

Análisis de inflación mediante métodos bayesianos

## � Solución de Problemas

### Error: "Undefined function 'histogram'"
**Causa**: No tiene instalado Statistics and Machine Learning Toolbox
**Solución**: 
- Activar licencia del Toolbox
- O reemplazar `histogram()` con `hist()`

### Error: "Undefined function 'lag0'"
**Causa**: Funciones no están en el path
**Solución**: 
```matlab
addpath(genpath('functions'))
```

### Error: "inflacion.xlsx not found"
**Causa**: Datos no están en la ubicación correcta
**Solución**: 
- Verificar que existe `data/inflacion.xlsx`
- Revisar ruta actual con `pwd`
- Cambiar directorio: `cd CHAPTER1`

### Convergencia lenta en Gibbs Sampling
**Causa**: Muchas iteraciones (reps=5000-25000)
**Solución**: 
- Aumentar `burn` para convergencia más lenta
- Reducir `reps` para pruebas (ej: 1000)
- Usar computador más potente

### Memoria insuficiente
**Causa**: Matrices `outY`, `outB` muy grandes
**Solución**: 
- Reducir `reps`
- Eliminar variables innecesarias con `clear`
- Dividir análisis en partes

## �📄 Licencia

[Especificar licencia según corresponda]

---

**Para ejecutar**: 
1. Abrir MATLAB
2. Navegar a la carpeta `CHAPTER1`
3. Ejecutar `Estimaci-inf.m`
