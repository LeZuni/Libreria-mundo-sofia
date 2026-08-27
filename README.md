# Base de Datos: Librería mundo de Sofia

## Descripción general

Esta base de datos modela el funcionamiento de una librería: catálogo de libros, autores, categorías, editoriales, clientes, pedidos, estados de pedido, métodos de pago y transacciones. El diseño sigue las reglas de normalización (hasta 3FN) para evitar redundancia de datos y mantener la integridad referencial mediante llaves foráneas.

## Orden de creación de las tablas

Las tablas se crean en un orden específico porque MySQL exige que toda tabla referenciada por una `FOREIGN KEY` exista antes de la tabla que la referencia:

1. `categorias`
2. `autores`
3. `editoriales`
4. `libros`
5. `libros_autores`
6. `clientes`
7. `estados_pedidos`
8. `metodos_pago`
9. `pedidos`
10. `pedidos_libros`
11. `transacciones`

## Descripción de cada tabla

### `categorias`
Catálogo independiente de categorías (ej. "Ficción", "Historia"). Se separó de `libros` para evitar repetir el nombre de la categoría en cada fila de libro — si diez libros son de "Ficción", ese texto se guarda una sola vez aquí y los libros solo almacenan el `id` correspondiente (`categoria_id`).

### `autores`
Guarda nombre, fecha de nacimiento y nacionalidad de cada autor. Es una entidad independiente porque, según el requerimiento, "un libro puede tener varios autores y un autor puede haber escrito varios libros" — es decir, existe una relación **muchos a muchos** entre libros y autores, que no puede resolverse con una simple columna en `libros`.

### `editoriales`
Igual que `categorias`, se separó la editorial en su propia tabla para no repetir el nombre de la editorial en cada libro. `libros.editorial` guarda solo el `id` (FK) de la editorial correspondiente.

### `libros`
Tabla central del catálogo. Contiene:
- `titulo`, `isbn` (con restricción `UNIQUE` para evitar libros duplicados con el mismo ISBN), `precio`, `stock`.
- `editorial` y `categoria_id` como llaves foráneas hacia `editoriales` y `categorias`, respectivamente, en vez de guardar el texto directamente (esto es lo que logra la 3FN: ningún atributo no clave depende de otro atributo no clave).

La relación con autores **no** se resuelve en esta tabla; se delega a `libros_autores`.

### `libros_autores`
Tabla puente (o "tabla intermedia") que resuelve la relación muchos a muchos entre `libros` y `autores`. Su llave primaria es la combinación de `libro_id` y `autor_id`, lo que garantiza que no se pueda asociar el mismo autor dos veces al mismo libro, y permite que un libro tenga múltiples autores y un autor aparezca en múltiples libros.

### `clientes`
Registra a las personas que compran en la librería: nombre, correo (con `UNIQUE` para impedir cuentas duplicadas con el mismo correo), teléfono y dirección. Es el punto de partida de la relación **uno a muchos** con `pedidos` (un cliente puede tener varios pedidos, pero cada pedido pertenece a un solo cliente).

### `estados_pedidos`
Catálogo de los posibles estados de un pedido (pendiente, procesado, completado). Se modela como tabla aparte — en vez de un `ENUM` o texto libre en `pedidos` — para poder agregar o modificar estados sin alterar la estructura de `pedidos`, y para mantener consistencia (todos los pedidos "pendientes" usan exactamente el mismo valor).

### `metodos_pago`
Catálogo de formas de pago (tarjeta de crédito, PayPal, etc.), separado por la misma razón que `estados_pedidos`: evitar texto repetido e inconsistente en `transacciones`.

### `pedidos`
Representa la compra que hace un cliente. Contiene `cliente_id` (FK a `clientes`), `fecha` (con valor por defecto `CURRENT_TIMESTAMP`) y `estado_id` (FK a `estados_pedidos`). No incluye los libros comprados directamente porque un pedido puede tener múltiples libros con cantidades distintas — eso se resuelve en `pedidos_libros`.

### `pedidos_libros`
Tabla puente que resuelve la relación muchos a muchos entre `pedidos` y `libros`, agregando el atributo `cantidad` (cuántas unidades de ese libro se compraron en ese pedido). La llave primaria compuesta (`pedido_id`, `libro_id`) evita que el mismo libro aparezca dos veces en el mismo pedido.

### `transacciones`
Registra el pago asociado a un pedido: `pedido_id` (FK), `total`, `fecha` y `tipo_pago_id` (FK a `metodos_pago`). Se modela como tabla separada de `pedidos` porque conceptualmente son dos eventos distintos (un pedido es la solicitud de compra; una transacción es el movimiento de dinero que la liquida), y porque en teoría un pedido podría generar más de un movimiento de pago (por ejemplo, pagos parciales).

## Relaciones resumidas

| Relación | Tipo | Resuelta por |
|---|---|---|
| Libros ↔ Autores | Muchos a muchos | `libros_autores` |
| Libros → Categorías | Muchos a uno | `libros.categoria_id` |
| Libros → Editoriales | Muchos a uno | `libros.editorial` |
| Clientes → Pedidos | Uno a muchos | `pedidos.cliente_id` |
| Pedidos ↔ Libros | Muchos a muchos (con cantidad) | `pedidos_libros` |
| Pedidos → Estados | Muchos a uno | `pedidos.estado_id` |
| Pedidos → Transacciones | Uno a muchos | `transacciones.pedido_id` |
| Transacciones → Métodos de pago | Muchos a uno | `transacciones.tipo_pago_id` |