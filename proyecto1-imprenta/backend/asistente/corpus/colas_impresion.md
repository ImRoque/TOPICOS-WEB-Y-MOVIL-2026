# Colas de impresion

## Como funcionan las colas
Cada trabajo entra a una cola de impresion: express, normal, programada o gran formato. La cola no la elige el empleado ni el asistente: la decide el recomendador del sistema con un modelo entrenado y las reglas del taller cuando se registra el trabajo.

## Cola express
Es para trabajos chicos que se necesitan en pocas horas. Se imprime en la Digital 1 y pasa al frente de la fila. Solo acepta trabajos de hasta 500 impresiones y no se abre cuando el taller esta muy lleno.

## Cola normal
Es para los trabajos del dia en orden de llegada. Se imprime en la Digital 2. El trabajo tiene que alcanzar a salir antes de la hora de entrega.

## Cola programada
Es para tirajes grandes o trabajos con al menos 24 horas de margen. Se imprime en la Offset y se agrupa con otros trabajos del mismo papel para el siguiente turno.

## Cola gran formato
Es para poster, lona y vinil. Se imprime en el plotter y hay que revisar que el archivo tenga buena resolucion.

## Que significa corregido
Cuando un pedido dice corregido quiere decir que el modelo sugeria una cola pero una regla del taller no la permitia, y se paso a la siguiente cola permitida. El motivo queda guardado en el pedido.

## Trabajo no viable
Si ninguna cola puede hacer el trabajo con esos datos, por ejemplo un tiraje muy grande con muy poco tiempo de entrega, el sistema lo marca como no viable y no deja confirmar el pedido. Hay que cambiar el tiempo de entrega o el trabajo y evaluarlo otra vez.
