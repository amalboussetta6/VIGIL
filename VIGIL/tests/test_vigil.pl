% VIGIL - Tests des regles, de l'inference recursive et de l'export.
:- use_module(library(plunit)).
:- ensure_loaded('../prolog/main.pl').
:- begin_tests(vigil).

% Cas de reference independant du moteur pour la regle composee.
faits_r25([echecs_repetes, connexion_inhabituelle,
           transfert_inhabituel, destination_non_autorisee]).
cas_regle(r25, Faits) :- faits_r25(Faits).
cas_regle(ID, Faits) :- ID \== r25, regle(ID, _, _, Faits).

ids_alertes_ip(IP, IDs) :-
    observations_ip(IP, O), detecter_alertes(O, A),
    findall(ID, member(alerte(ID, _, _, _), A), Liste), sort(Liste, IDs).

alertes_demo(Alertes) :-
    donnees_demo(D), get_dict(analyses, D, Analyses),
    findall(A, (member(X, Analyses), get_dict(alertes, X, As), member(A, As)), Alertes).

test(nombre_regles, true(N == 25)) :-
    findall(ID, regle(ID, _, _, _), IDs), length(IDs, N).
test(identifiants_uniques) :-
    findall(ID, regle(ID, _, _, _), IDs), sort(IDs, U),
    length(IDs, N), length(U, N).
test(conditions_non_vides, [forall(regle(_, _, _, Cs))]) :-
    assertion(Cs \= []).
test(gravites_valides, [forall(regle(_, _, G, _))]) :-
    assertion(memberchk(G, [low, medium, high, critical])).
test(declenchement_des_regles, [forall(regle(ID, C, G, Cs))]) :-
    once(cas_regle(ID, Faits)),
    assertion(once(detecter_alerte(Faits, ID, C, G, Cs))).
test(condition_manquante,
     [forall((regle(ID, _, _, _), cas_regle(ID, Faits), select(_, Faits, Reste)))]) :-
    assertion(\+ detecter_alerte(Reste, ID, _, _, _)).
test(observations_vides, true(A == [])) :- detecter_alertes([], A).
test(observation_inconnue, true(A == [])) :- detecter_alertes([inconnue], A).

test(scenario_normal, true(IDs == [])) :- ids_alertes_ip('10.0.0.1', IDs).
test(scenario_maintenance, true(IDs == [])) :- ids_alertes_ip('10.0.0.2', IDs).
test(scenario_suspect, true(IDs == [r01,r09,r25])) :- ids_alertes_ip('10.0.0.5', IDs).
test(scenario_critique, true(IDs == [r17])) :- ids_alertes_ip('10.0.0.8', IDs).
test(classification_normale, true(E == normale)) :- once(classification([connexion_reussie], E)).
test(classification_suspecte, true(E == suspecte)) :-
    once(classification([echecs_repetes,connexion_inhabituelle], E)).

test(explication_valide) :-
    with_output_to(string(T), once(comment([echecs_repetes,connexion_inhabituelle], r01))),
    assertion(sub_string(T, _, _, _, "r01")),
    assertion(sub_string(T, _, _, _, "echecs repetes")),
    assertion(sub_string(T, _, _, _, "connexion inhabituelle")).
test(explication_injustifiee, [fail]) :- comment([echecs_repetes], r01).

test(reponse_positive_courte, true(R == oui)) :- once(valider_reponse("o", echecs_repetes, R)).
test(reponse_positive_complete, true(R == oui)) :- once(valider_reponse("oui", echecs_repetes, R)).
test(reponse_negative_courte, true(R == non)) :- once(valider_reponse("n", echecs_repetes, R)).
test(reponse_negative_complete, true(R == non)) :- once(valider_reponse("non", echecs_repetes, R)).

test(nombre_evenements, true(N == 10)) :- evenements_json(E), length(E, N).
test(nombre_adresses, true(N == 4)) :- adresses_ip(IPs), length(IPs, N).
test(donnees_dashboard) :-
    donnees_demo(D), get_dict(evenements, D, E), get_dict(analyses, D, A),
    length(E, 10), length(A, 4).
test(total_alertes_exportees, true(N == 4)) :- alertes_demo(A), length(A, N).
test(total_alertes_critiques, true(N == 2)) :-
    alertes_demo(A), findall(X, (member(X,A), get_dict(gravite,X,critical)), C), length(C,N).
test(export_interactif) :-
    donnees_interactives([echecs_repetes,connexion_inhabituelle], D),
    get_dict(mode,D,interaction), get_dict(analyses,D,[A]), get_dict(nombre_alertes,A,1).

% Nouveaux tests specifiques au raisonnement multiniveau.
test(r25_structure, true(IDs == [r01,r09])) :-
    faits_r25(O), once(solve(diagnostic(intrusion_probable,O), P)),
    P = preuve_regle(r25,intrusion_probable,critical,Enfants),
    findall(ID, member(preuve_regle(ID,_,_,_),Enfants), IDs).
test(r25_preuves_elementaires) :-
    faits_r25(O), once(preuve_alerte(O,r25,P)), faits_preuve(P,F),
    assertion(F == O).
test(r25_conclusion_injectee, [fail]) :-
    detecter_alerte([authentification_suspecte,transfert_suspect],r25,_,_,_).
test(r25_une_seule_branche, [fail]) :-
    detecter_alerte([echecs_repetes,connexion_inhabituelle],r25,_,_,_).
test(r25_pas_de_doublons, true(N == 1)) :-
    faits_r25(O), append(O,O,Doubles),
    findall(r25,detecter_alerte(Doubles,r25,_,_,_),As), length(As,N).
test(garde_anti_cycle, [fail]) :-
    faits_r25(O), prouver_regle(r25,O,[intrusion_probable],_).
test(questions_uniques_et_observables) :-
    conditions_du_systeme(Cs), sort(Cs,Cs), length(Cs,N), assertion(N >= 10),
    assertion(\+ (member(C,Cs), regle(_,C,_,_))).
test(memorisation_des_reponses, true(O == [echecs_repetes])) :-
    observations_positives([reponse(echecs_repetes,oui),reponse(connexion_inhabituelle,non)],O).
test(r25_explication_multiniveau) :-
    faits_r25(O), with_output_to(string(T),once(comment(O,r25))),
    forall(member(ID,["r25","r01","r09"]), assertion(sub_string(T,_,_,_,ID))).
test(r25_export_arbre) :-
    alertes_demo(As), once((member(A,As), get_dict(id,A,r25))),
    get_dict(preuve,A,P), get_dict(id,P,r25), get_dict(enfants,P,[G,D]),
    get_dict(id,G,r01), get_dict(id,D,r09), get_dict(enfants,G,[F1,F2]),
    get_dict(type,F1,fait), get_dict(type,F2,fait),
    get_dict(preuves,A,Faits), length(Faits,4).
:- end_tests(vigil).
