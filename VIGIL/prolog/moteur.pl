% VIGIL - Moteur d'inference en chainage arriere recursif.
:- ensure_loaded('regles.pl').

% Une observation elementaire n'est pas une conclusion de regle.
condition_observable(C) :-
    regle(_, _, _, Conditions),
    member(C, Conditions),
    \+ regle(_, C, _, _).

% La preuve d'un fait elementaire se termine dans les observations.
prouver_condition(C, Observations, _, fait(C)) :-
    \+ regle(_, C, _, _),
    memberchk(C, Observations).

% Si C est une conclusion, prouver recursivement une regle qui la produit.
prouver_condition(C, Observations, Visites, Preuve) :-
    regle(ID, C, _, _),
    prouver_regle(ID, Observations, Visites, Preuve).

% La liste Visites evite les cycles sur un meme chemin de preuve.
prouver_regle(ID, Observations, Visites,
              preuve_regle(ID, Conclusion, Gravite, Enfants)) :-
    regle(ID, Conclusion, Gravite, Conditions),
    \+ memberchk(Conclusion, Visites),
    prouver_conditions(Conditions, Observations,
                       [Conclusion | Visites], Enfants).

% Une conjonction est vraie si toutes ses conditions sont prouvees.
prouver_conditions([], _, _, []).
prouver_conditions([C | Reste], Observations, Visites, [P | Ps]) :-
    prouver_condition(C, Observations, Visites, P),
    prouver_conditions(Reste, Observations, Visites, Ps).

conditions_valides(Conditions, Observations) :-
    once(prouver_conditions(Conditions, Observations, [], _)).

% Interface de preuve structuree, specialisee au domaine de VIGIL.
% Contrairement a un meta-interpreteur general, elle interprete regle/4.
solve(diagnostic(Conclusion, Observations), Preuve) :-
    regle(ID, Conclusion, _, _),
    prouver_regle(ID, Observations, [], Preuve).

% Une preuve par identifiant de regle (meme si plusieurs preuves existent).
preuve_alerte(Observations, ID, Preuve) :-
    regle(ID, _, _, _),
    once(prouver_regle(ID, Observations, [], Preuve)).

% Interface conservee pour les autres modules.
detecter_alerte(Observations, ID, Conclusion, Gravite, Conditions) :-
    regle(ID, Conclusion, Gravite, Conditions),
    once(prouver_regle(ID, Observations, [], _)).

detecter_alertes(Observations, Alertes) :-
    findall(alerte(ID, Conclusion, Gravite, Conditions),
            detecter_alerte(Observations, ID, Conclusion, Gravite, Conditions),
            Alertes).

classification(Observations, normale) :-
    detecter_alertes(Observations, []).
classification(Observations, suspecte) :-
    detecter_alertes(Observations, [_ | _]).

% Extraire les faits elementaires d'un arbre de preuve.
faits_preuve(fait(C), [C]).
faits_preuve(preuve_regle(_, _, _, Enfants), Faits) :-
    maplist(faits_preuve, Enfants, Listes),
    append(Listes, Tous),
    list_to_set(Tous, Faits).
