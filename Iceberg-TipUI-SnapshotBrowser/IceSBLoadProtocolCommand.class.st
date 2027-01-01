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
	context methodsForSelectedProtocol do: [ :methodDefinition |
		loader addDefinition: methodDefinition ].
	loader load
]

{ #category : 'accessing - selection' }
IceSBLoadProtocolCommand >> selectedProtocol [

	^ context protocolSelection
]
