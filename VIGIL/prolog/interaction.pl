% VIGIL - Questionnaire et memorisation des reponses pendant la session.
:- ensure_loaded('explication.pl').
:- use_module(library(readutil)).

% Ne jamais demander a l'utilisateur de fournir une conclusion deduite.
% sort/2 supprime les doublons : chaque observation est demandee une fois.
conditions_du_systeme(Conditions) :-
    findall(C, condition_observable(C), Liste),
    sort(Liste, Conditions).

poser_question(Condition, Reponse) :-
    texte_lisible(Condition, Texte),
    format('~w ? (o/n) : ', [Texte]),
    flush_output,
    read_line_to_string(user_input, Ligne),
    Ligne \== end_of_file,
    normalize_space(string(Propre), Ligne),
    string_lower(Propre, Minuscule),
    valider_reponse(Minuscule, Condition, Reponse).

valider_reponse("o", _, oui).
valider_reponse("oui", _, oui).
valider_reponse("n", _, non).
valider_reponse("non", _, non).
valider_reponse(Texte, Condition, Reponse) :-
    \+ memberchk(Texte, ["o", "oui", "n", "non"]),
    writeln('Reponse invalide. Choisissez o ou n.'),
    poser_question(Condition, Reponse).

% Les reponses positives ET negatives sont conservees dans une liste.
questionnaire_reponses([], []).
questionnaire_reponses([C | Reste], [reponse(C, R) | Suite]) :-
    poser_question(C, R),
    questionnaire_reponses(Reste, Suite).

observations_positives(Reponses, Observations) :-
    findall(C, member(reponse(C, oui), Reponses), Observations).

questionnaire(Conditions, Observations) :-
    questionnaire_reponses(Conditions, Reponses),
    observations_positives(Reponses, Observations).

saisir_observations(Observations) :-
    conditions_du_systeme(Conditions),
    questionnaire(Conditions, Observations).

lancer_analyse :-
    saisir_observations(Observations),
    expliquer_tout(Observations).
