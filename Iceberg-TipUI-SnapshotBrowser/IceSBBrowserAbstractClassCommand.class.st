"
I am an abstract class to manage the snapshot browser commands about classes.
"
Class {
	#name : 'IceSBBrowserAbstractClassCommand',
	#superclass : 'IceSnapshotBrowserCommand',
	#category : 'Iceberg-TipUI-SnapshotBrowser-Commands',
	#package : 'Iceberg-TipUI-SnapshotBrowser',
	#tag : 'Commands'
}

{ #category : 'testing' }
IceSBBrowserAbstractClassCommand >> canBeExecuted [ 

	^ self selectedClass isNotNil
]
