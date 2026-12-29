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

	^ self selectedProtocol isNotNil
]

{ #category : 'executing' }
IceSBLoadProtocolCommand >> execute [
	"Load the selected protocol"

	self selectedProtocol load
]

{ #category : 'accessing - selection' }
IceSBLoadProtocolCommand >> selectedProtocol [

	^ context protocolSelection 
]
