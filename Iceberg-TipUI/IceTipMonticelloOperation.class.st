"
I show an operation of a Monticello merge, an `MCPatchOperation`, in the merge window of Iceberg. I answer what the window asks an `IceOperationMerge`.

As there, the left side is the incoming version and the right side is the current one. For example, this keeps the code of the image:

	(IceTipMonticelloOperation on: aMCPatchOperation) selectRight
"
Class {
	#name : 'IceTipMonticelloOperation',
	#superclass : 'Object',
	#instVars : [
		'operation'
	],
	#category : 'Iceberg-TipUI-View-Merge',
	#package : 'Iceberg-TipUI',
	#tag : 'View-Merge'
}

{ #category : 'instance creation' }
IceTipMonticelloOperation class >> on: aMCPatchOperation [

	^ self new
		  operation: aMCPatchOperation;
		  yourself
]

{ #category : 'accessing' }
IceTipMonticelloOperation >> actualClass [

	^ self definition actualClass
]

{ #category : 'resolution' }
IceTipMonticelloOperation >> clearSelection [

	operation clearChoice
]

{ #category : 'private' }
IceTipMonticelloOperation >> contentsOf: aDefinition [
	"Answer all that can differ: the comment of a class, and the protocol of a method. A side without the definition is empty."

	aDefinition ifNil: [ ^ '' ].
	^ aDefinition isClassDefinition
		  ifTrue: [ aDefinition fullDefinitionString ]
		  ifFalse: [ aDefinition diffSource ]
]

{ #category : 'accessing' }
IceTipMonticelloOperation >> contextClass [
	"Only the source of a method is compiled in a class"

	self definition isMethodDefinition ifFalse: [ ^ nil ].
	^ self actualClass
]

{ #category : 'accessing' }
IceTipMonticelloOperation >> definition [

	^ operation definition
]

{ #category : 'accessing' }
IceTipMonticelloOperation >> description [
	"The summary of a method does not say its side"

	| definition |
	definition := self definition.
	^ definition isMethodDefinition
		  ifTrue: [
			  '{1}>>{2}' format: {
				  definition fullClassName.
				  definition selector } ]
		  ifFalse: [ definition summary ]
]

{ #category : 'accessing' }
IceTipMonticelloOperation >> icon [

	operation isConflict ifFalse: [ ^ operation icon ].
	operation isResolved ifFalse: [ ^ self iconNamed: #uncommentedClass ].
	^ self iconNamed: (operation remoteChosen
		   ifTrue: [ #forward ]
		   ifFalse: [ #changeBlock ])
]

{ #category : 'testing' }
IceTipMonticelloOperation >> isConflict [

	^ operation isConflict
]

{ #category : 'testing' }
IceTipMonticelloOperation >> isResolved [

	^ operation isResolved
]

{ #category : 'accessing' }
IceTipMonticelloOperation >> key [
	"Sort me by class, then by side and selector"

	^ self definition sortKey
]

{ #category : 'accessing' }
IceTipMonticelloOperation >> leftContents [

	^ self contentsOf: operation targetDefinition
]

{ #category : 'accessing' }
IceTipMonticelloOperation >> leftOperation [

	^ operation
]

{ #category : 'accessing' }
IceTipMonticelloOperation >> operation: aMCPatchOperation [

	operation := aMCPatchOperation
]

{ #category : 'accessing' }
IceTipMonticelloOperation >> rightContents [

	^ self contentsOf: operation baseDefinition
]

{ #category : 'resolution' }
IceTipMonticelloOperation >> selectLeft [

	operation chooseRemote
]

{ #category : 'resolution' }
IceTipMonticelloOperation >> selectRight [

	operation chooseLocal
]
