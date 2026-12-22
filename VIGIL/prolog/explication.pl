% VIGIL - Explication des conclusions par arbre de preuve.
:- ensure_loaded('moteur.pl').

texte_lisible(Atome, Texte) :-
    atomic_list_concat(Mots, '_', Atome),
    atomic_list_concat(Mots, ' ', Texte).

% Affichage recursif de chaque fait et de chaque regle.
afficher_preuve(fait(C), Profondeur) :-
    Espaces is Profondeur * 4,
    texte_lisible(C, Texte),
    format('~*c[OK] ~w~n', [Espaces, 32, Texte]).
afficher_preuve(preuve_regle(ID, Conclusion, Gravite, Enfants), Profondeur) :-
    Espaces is Profondeur * 4,
    texte_lisible(Conclusion, Texte),
    format('~*cRegle ~w : ~w (~w)~n', [Espaces, 32, ID, Texte, Gravite]),
    Suivante is Profondeur + 1,
    forall(member(P, Enfants), afficher_preuve(P, Suivante)).

% Repondre a la question : comment cette conclusion est-elle obtenue ?
comment(Observations, ID) :-
    preuve_alerte(Observations, ID, Preuve),
    afficher_preuve(Preuve, 0).

expliquer_tout(Observations) :-
    detecter_alertes(Observations, Alertes),
    presenter_resultats(Observations, Alertes).

presenter_resultats(_, []) :-
    writeln('Aucune alerte deduite avec les observations disponibles.').
presenter_resultats(Observations, Alertes) :-
    Alertes = [_ | _],
    length(Alertes, N),
    format('Nombre d alertes : ~w~n', [N]),
    forall(member(alerte(ID, _, _, _), Alertes),
           (nl, comment(Observations, ID))).
