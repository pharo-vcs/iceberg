Extension { #name : 'MCClassDefinition' }

{ #category : '*Iceberg' }
MCClassDefinition >> fullDefinitionString [
	^ String streamContents: [:stream | 
		self printDefinitionOn: stream.
		stream cr; cr.
		stream << self comment ]
]

{ #category : '*Iceberg-Changes' }
MCClassDefinition >> removeMetaSideVariables [
	
	variables := variables reject: [ :e | e isClassInstanceVariable ].

]

{ #category : '*Iceberg' }
MCClassDefinition >> withClassSideOf: aMCClassDefinition [
	"Answer a copy of me that has the class side of another version of the class: its class instance variables and its class traits."

	^ self copy
		  removeMetaSideVariables;
		  classInstVarNames: aMCClassDefinition classInstVarNames;
		  classTraitComposition: aMCClassDefinition classTraitComposition;
		  yourself
]
