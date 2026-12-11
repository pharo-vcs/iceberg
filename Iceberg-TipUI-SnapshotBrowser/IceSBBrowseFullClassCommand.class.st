"
I am a command used to browse a selected class of the snapshot browser.
"
Class {
	#name : 'IceSBBrowseFullClassCommand',
	#superclass : 'IceSBBrowserAbstractClassCommand',
	#category : 'Iceberg-TipUI-SnapshotBrowser-Commands',
	#package : 'Iceberg-TipUI-SnapshotBrowser',
	#tag : 'Commands'
}

{ #category : 'defaults' }
IceSBBrowseFullClassCommand class >> defaultName [

	^ 'Browse full'
]

{ #category : 'testing' }
IceSBBrowseFullClassCommand >> canBeExecuted [ 

	^ super canBeExecuted and: [ self selectedClassIsLoaded ]
]

{ #category : 'executing' }
IceSBBrowseFullClassCommand >> execute [
	"Browse the selected class"

	(self class environment at: self selectedClass) browse
]
