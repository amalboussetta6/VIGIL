window.VIGIL_DATA =  {
  "analyses": [
    {
      "alertes": [],
      "etat":"normale",
      "ip":"10.0.0.1",
      "nombre_alertes":0,
      "observations": ["communication_detectee", "connexion_reussie" ]
    },
    {
      "alertes": [],
      "etat":"normale",
      "ip":"10.0.0.2",
      "nombre_alertes":0,
      "observations": ["configuration_modifiee", "protection_desactivee" ]
    },
    {
      "alertes": [
	{
	  "conclusion":"authentification suspecte",
	  "conditions": ["echecs_repetes", "connexion_inhabituelle" ],
	  "gravite":"medium",
	  "id":"r01",
	  "preuve": {
	    "conclusion":"authentification suspecte",
	    "enfants": [
	      {"texte":"echecs repetes","type":"fait"},
	      {"texte":"connexion inhabituelle","type":"fait"}
	    ],
	    "gravite":"medium",
	    "id":"r01",
	    "type":"regle"
	  },
	  "preuves": ["echecs repetes", "connexion inhabituelle" ]
	},
	{
	  "conclusion":"transfert suspect",
	  "conditions": ["transfert_inhabituel", "destination_non_autorisee" ],
	  "gravite":"high",
	  "id":"r09",
	  "preuve": {
	    "conclusion":"transfert suspect",
	    "enfants": [
	      {"texte":"transfert inhabituel","type":"fait"},
	      {"texte":"destination non autorisee","type":"fait"}
	    ],
	    "gravite":"high",
	    "id":"r09",
	    "type":"regle"
	  },
	  "preuves": ["transfert inhabituel", "destination non autorisee" ]
	},
	{
	  "conclusion":"intrusion probable",
	  "conditions": ["authentification_suspecte", "transfert_suspect" ],
	  "gravite":"critical",
	  "id":"r25",
	  "preuve": {
	    "conclusion":"intrusion probable",
	    "enfants": [
	      {
		"conclusion":"authentification suspecte",
		"enfants": [
		  {"texte":"echecs repetes","type":"fait"},
		  {"texte":"connexion inhabituelle","type":"fait"}
		],
		"gravite":"medium",
		"id":"r01",
		"type":"regle"
	      },
	      {
		"conclusion":"transfert suspect",
		"enfants": [
		  {"texte":"transfert inhabituel","type":"fait"},
		  {"texte":"destination non autorisee","type":"fait"}
		],
		"gravite":"high",
		"id":"r09",
		"type":"regle"
	      }
	    ],
	    "gravite":"critical",
	    "id":"r25",
	    "type":"regle"
	  },
	  "preuves": [
	    "echecs repetes",
	    "connexion inhabituelle",
	    "transfert inhabituel",
	    "destination non autorisee"
	  ]
	}
      ],
      "etat":"suspecte",
      "ip":"10.0.0.5",
      "nombre_alertes":3,
      "observations": [
	"connexion_inhabituelle",
	"destination_non_autorisee",
	"echecs_repetes",
	"transfert_inhabituel"
      ]
    },
    {
      "alertes": [
	{
	  "conclusion":"protection desactivee suspecte",
	  "conditions": ["protection_desactivee", "activite_non_planifiee" ],
	  "gravite":"critical",
	  "id":"r17",
	  "preuve": {
	    "conclusion":"protection desactivee suspecte",
	    "enfants": [
	      {"texte":"protection desactivee","type":"fait"},
	      {"texte":"activite non planifiee","type":"fait"}
	    ],
	    "gravite":"critical",
	    "id":"r17",
	    "type":"regle"
	  },
	  "preuves": ["protection desactivee", "activite non planifiee" ]
	}
      ],
      "etat":"suspecte",
      "ip":"10.0.0.8",
      "nombre_alertes":1,
      "observations": ["activite_non_planifiee", "protection_desactivee" ]
    }
  ],
  "evenements": [
    {
      "description":"connexion reussie",
      "heure":"08:00",
      "ip":"10.0.0.1",
      "observation":"connexion_reussie"
    },
    {
      "description":"communication detectee",
      "heure":"08:15",
      "ip":"10.0.0.1",
      "observation":"communication_detectee"
    },
    {
      "description":"protection desactivee",
      "heure":"09:00",
      "ip":"10.0.0.2",
      "observation":"protection_desactivee"
    },
    {
      "description":"configuration modifiee",
      "heure":"09:15",
      "ip":"10.0.0.2",
      "observation":"configuration_modifiee"
    },
    {
      "description":"echecs repetes",
      "heure":"10:00",
      "ip":"10.0.0.5",
      "observation":"echecs_repetes"
    },
    {
      "description":"connexion inhabituelle",
      "heure":"10:05",
      "ip":"10.0.0.5",
      "observation":"connexion_inhabituelle"
    },
    {
      "description":"transfert inhabituel",
      "heure":"10:10",
      "ip":"10.0.0.5",
      "observation":"transfert_inhabituel"
    },
    {
      "description":"destination non autorisee",
      "heure":"10:15",
      "ip":"10.0.0.5",
      "observation":"destination_non_autorisee"
    },
    {
      "description":"protection desactivee",
      "heure":"11:00",
      "ip":"10.0.0.8",
      "observation":"protection_desactivee"
    },
    {
      "description":"activite non planifiee",
      "heure":"11:05",
      "ip":"10.0.0.8",
      "observation":"activite_non_planifiee"
    }
  ],
  "mode":"simulation",
  "projet":"VIGIL"
};
