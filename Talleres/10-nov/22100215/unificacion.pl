requiere(peligrosa, numero_un).
requiere(sobredimensionada, permiso).

mismo_puente(embarque(_, _, _, Puente, _), embarque(_, _, _, Puente, _)).

falta(embarque(_, _, Tipo, _, Documentos), Doc) :-
    requiere(Tipo, Doc),
    \+ member(Doc, Documentos).

aplica_descuento(Peso, descuento(Umbral, _, a_partir_de)) :-
    Peso >= Umbral.
aplica_descuento(Peso, descuento(Umbral, _, mas_de)) :-
    Peso > Umbral.
