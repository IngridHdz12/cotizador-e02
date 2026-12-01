:- ensure_loaded(variante).

% --- Cotizacion individual ---
% cotizar(+Embarque, -Resultado)

cotizar(Embarque, error(Id, Motivo)) :-
    Embarque = embarque(Id, _, _, _, _, _, _),
    rechazo(Embarque, Motivo),
    !.

cotizar(Embarque,
        ok(Id, cotizacion(FleteBruto, Descuento, Flete, CuotaPuente, Recargo, AjusteMinimo, Total))) :-
    Embarque = embarque(Id, PesoKg, DistanciaKm, Tipo, Puente, _, _),
    \+ rechazo(Embarque, _),
    tarifa_km(TarifaKm),
    FleteBruto is DistanciaKm * TarifaKm,
    calcular_descuento(PesoKg, FleteBruto, Descuento),
    Flete is FleteBruto - Descuento,
    cuota_puente(Puente, CuotaPuente),
    calcular_base_recargo(Flete, CuotaPuente, BaseRecargo),
    recargo(Tipo, PctRecargo, FijaRecargo),
    pct(BaseRecargo, PctRecargo, RecargoPorcentual),
    Recargo is RecargoPorcentual + FijaRecargo,
    Subtotal is Flete + CuotaPuente + Recargo,
    calcular_minimo(Subtotal, AjusteMinimo, Total).

% --- Reglas de rechazo en orden (una clausula por motivo) ---

rechazo(embarque(_, PesoKg, _, _, _, _, _), peso_invalido) :-
    PesoKg =< 0.

rechazo(embarque(_, _, DistanciaKm, _, _, _, _), distancia_invalida) :-
    DistanciaKm =< 0.

rechazo(embarque(_, PesoKg, _, Tipo, _, _, _), excede_peso_maximo) :-
    Tipo \= sobredimensionada,
    peso_maximo(PesoMax),
    PesoKg > PesoMax.

rechazo(embarque(_, _, _, peligrosa, _, none, _), falta_numero_un).

rechazo(embarque(_, _, _, sobredimensionada, _, _, none), falta_permiso).

rechazo(embarque(_, _, _, Tipo, _, _, _), tipo_desconocido) :-
    \+ recargo(Tipo, _, _).

rechazo(embarque(_, _, _, _, Puente, _, _), puente_desconocido) :-
    \+ cuota_puente(Puente, _).

% --- Auxiliares de calculo (sin puntos de eleccion abiertos) ---

pct(Monto, Pct, Resultado) :-
    Resultado is (Monto * Pct + 50) // 100.

calcular_descuento(PesoKg, FleteBruto, Descuento) :-
    descuento(UmbralKg, Pct, a_partir_de),
    PesoKg >= UmbralKg,
    !,
    pct(FleteBruto, Pct, Descuento).

calcular_descuento(PesoKg, FleteBruto, Descuento) :-
    descuento(UmbralKg, Pct, mas_de),
    PesoKg > UmbralKg,
    !,
    pct(FleteBruto, Pct, Descuento).

calcular_descuento(_, _, 0).

calcular_base_recargo(Flete, _, Flete) :-
    base_recargo(flete),
    !.

calcular_base_recargo(Flete, CuotaPuente, Base) :-
    base_recargo(subtotal),
    !,
    Base is Flete + CuotaPuente.

calcular_minimo(Subtotal, AjusteMinimo, Total) :-
    minimo(Minimo),
    Subtotal < Minimo,
    !,
    Total = Minimo,
    AjusteMinimo is Minimo - Subtotal.

calcular_minimo(Subtotal, 0, Subtotal).

% --- Resumen de lote (recursion propia sobre la lista) ---
% resumen(+Embarques, -Resumen)

resumen(Embarques, resumen(Cotizados, Rechazados, Total, [comercio_mundial-TotalCM, colombia-TotalCol])) :-
    procesar_lote(Embarques, Cotizados, Rechazados, Total, TotalCM, TotalCol).

% Caso base: lista vacia
procesar_lote([], 0, [], 0, 0, 0).

% Caso recursivo: evalua Resultado sin pre-unificar y acumula en orden de llegada
procesar_lote([Embarque | Resto], Cotizados, Rechazados, Total, TotalCM, TotalCol) :-
    cotizar(Embarque, Resultado),
    procesar_lote(Resto, CotResto, RechResto, TotResto, CM_Resto, Col_Resto),
    acumular_resultado(Resultado, Embarque, CotResto, RechResto, TotResto, CM_Resto, Col_Resto,
                       Cotizados, Rechazados, Total, TotalCM, TotalCol).

acumular_resultado(ok(_, cotizacion(_, _, _, _, _, _, TotalEmb)),
                   embarque(_, _, _, _, Puente, _, _),
                   CotResto, RechResto, TotResto, CM_Resto, Col_Resto,
                   Cotizados, RechResto, Total, TotalCM, TotalCol) :-
    Cotizados is CotResto + 1,
    Total is TotResto + TotalEmb,
    acumular_puente(Puente, TotalEmb, CM_Resto, Col_Resto, TotalCM, TotalCol).

acumular_resultado(error(Id, Motivo),
                   _,
                   CotResto, RechResto, TotResto, CM_Resto, Col_Resto,
                   CotResto, [Id-Motivo | RechResto], TotResto, CM_Resto, Col_Resto).

acumular_puente(comercio_mundial, Monto, CM, Col, NuevoCM, Col) :-
    NuevoCM is CM + Monto.

acumular_puente(colombia, Monto, CM, Col, CM, NuevoCol) :-
    NuevoCol is Col + Monto.