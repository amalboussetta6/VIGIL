% VIGIL - Base de connaissances : regles de production.
% regle(Identifiant, Conclusion, Gravite, Conditions).
% Les conditions peuvent etre des observations ou des conclusions deduites.

% Authentification
regle(r01, authentification_suspecte, medium, [echecs_repetes, connexion_inhabituelle]).
regle(r02, acces_compte_bloque, high, [compte_bloque, tentative_connexion]).
regle(r03, connexion_suspecte, medium, [connexion_reussie, appareil_inconnu]).
regle(r04, activite_compte_suspecte, high, [compte_inactif, connexion_reussie]).
regle(r05, anomalie_mfa, high, [demande_mfa_inhabituelle, refus_mfa]).

% Activite reseau
regle(r06, trafic_suspect, medium, [trafic_inhabituel, activite_non_planifiee]).
regle(r07, communication_suspecte, high, [destination_signalee, communication_detectee]).
regle(r08, saturation_reseau, high, [trafic_eleve, service_indisponible]).
regle(r09, transfert_suspect, high, [transfert_inhabituel, destination_non_autorisee]).
regle(r10, activite_reseau_non_autorisee, medium, [service_non_autorise, communication_detectee]).

% Controle des acces
regle(r11, acces_non_autorise, high, [acces_ressource_protegee, permission_absente]).
regle(r12, elevation_privileges, critical, [privileges_augmentes, approbation_absente]).
regle(r13, consultation_suspecte, high, [acces_donnees_sensibles, consultation_inhabituelle]).
regle(r14, modification_permissions, critical, [permissions_modifiees, modification_non_autorisee]).
regle(r15, activite_admin_suspecte, high, [compte_administrateur, connexion_inhabituelle]).

% Integrite du systeme
regle(r16, configuration_suspecte, high, [configuration_modifiee, modification_non_autorisee]).
regle(r17, protection_desactivee_suspecte, critical, [protection_desactivee, activite_non_planifiee]).
regle(r18, suppression_journaux, critical, [journaux_supprimes, approbation_absente]).
regle(r19, logiciel_suspect, medium, [logiciel_inconnu, execution_detectee]).
regle(r20, integrite_compromise, high, [fichier_critique_modifie, modification_non_autorisee]).

% Comportement et correlation logique
regle(r21, activite_hors_horaires, medium, [connexion_hors_horaires, activite_non_planifiee]).
regle(r22, sessions_suspectes, high, [sessions_simultanees, localisations_incompatibles]).
regle(r23, session_abandonnee, low, [session_prolongee, absence_activite]).
regle(r24, tentatives_acces_suspectes, high, [refus_acces_repetes, ressource_sensible_ciblee]).

% R25 ne repose plus directement sur quatre observations :
% elle exige deux conclusions intermediaires (R01 et R09).
regle(r25, intrusion_probable, critical,
      [authentification_suspecte, transfert_suspect]).
