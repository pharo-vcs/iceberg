Extension { #name : 'MCPackageLoader' }

{ #category : '*Iceberg' }
MCPackageLoader >> applyDefinition: anIceDefinition [

	self addDefinition: anIceDefinition asMCDefinition
]

{ #category : '*Iceberg' }
MCPackageLoader >> applyModification: anIceModification [

	self
		modifyDefinition: anIceModification rightDefinition asMCDefinition
		to: anIceModification leftDefinition asMCDefinition
]
