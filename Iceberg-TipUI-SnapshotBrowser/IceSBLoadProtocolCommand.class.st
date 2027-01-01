"
I am the snapshot browser command that loads the methods of the selected protocol.
"
Class {
	#name : 'IceSBLoadProtocolCommand',
	#superclass : 'IceSnapshotBrowserCommand',
	#category : 'Iceberg-TipUI-SnapshotBrowser-Commands',
	#package : 'Iceberg-TipUI-SnapshotBrowser',
	#tag : 'Commands'
}

{ #category : 'defaults' }
IceSBLoadProtocolCommand class >> defaultName [

	^ 'Load protocol...'
]

{ #category : 'testing' }
IceSBLoadProtocolCommand >> canBeExecuted [

	^ self selectedProtocol isNotNil and: [ self selectedClassIsLoaded ]
]

{ #category : 'executing' }
IceSBLoadProtocolCommand >> execute [
	"Load all methods of the selected protocol"

	| loader |
	loader := MCPackageLoader new.
	self methodDefinitionsForSelectedProtocol do: [ :methodDefinition |
		loader addDefinition: methodDefinition ].
	loader load
]

{ #category : 'private' }
IceSBLoadProtocolCommand >> methodDefinitionsForSelectedProtocol [

	| protocol methods |
	protocol := self selectedProtocol.
	protocol ifNil: [ ^ #(  ) ].
	methods := context methodsForSelectedClass.
	protocol = '-- all --' ifTrue: [ ^ methods ].
	^ methods select: [ :each | each protocol = protocol ]
]

{ #category : 'accessing - selection' }
IceSBLoadProtocolCommand >> selectedProtocol [

	^ context protocolSelection
]
