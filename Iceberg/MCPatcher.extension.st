Extension { #name : 'MCPatcher' }

{ #category : '*Iceberg' }
MCPatcher >> applyDefinition: anIceDefinition [
	"Put the definition in my snapshot, whatever version of it the snapshot holds.
	In a merge, the changes start from the common ancestor, while my snapshot is the branch that receives them: it can hold another version of the definition, or none when that branch removed it."

	| newDefinition |
	newDefinition := anIceDefinition asMCDefinition.
	definitions
		definitionLike: newDefinition
		ifPresent: [ :current | self addDefinition: (anIceDefinition asMCDefinitionReplacing: current) ]
		ifAbsent: [ self addDefinition: newDefinition ]
]

{ #category : '*Iceberg' }
MCPatcher >> applyModification: anIceModification [

	self applyDefinition: anIceModification leftDefinition
]
