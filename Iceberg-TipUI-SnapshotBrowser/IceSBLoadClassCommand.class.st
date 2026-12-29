"
I am a command to load a class in the snapshot browser.
"
Class {
	#name : 'IceSBLoadClassCommand',
	#superclass : 'IceSBBrowserAbstractClassCommand',
	#category : 'Iceberg-TipUI-SnapshotBrowser-Commands',
	#package : 'Iceberg-TipUI-SnapshotBrowser',
	#tag : 'Commands'
}

{ #category : 'defaults' }
IceSBLoadClassCommand class >> defaultName [

	^ 'Load class...'
]

{ #category : 'executing' }
IceSBLoadClassCommand >> execute [
	"Load the selected class"

	| loader |
	self packageClasses
		detect: [ :ea | ea className = self selectedClass ]
		ifFound: [ :aClass | 

			loader := MCPackageLoader new.
			loader addDefinition: aClass.

			self methodsForSelectedClass 
				do: [ :m | loader addDefinition: m ].
			
			loader load ]
]

{ #category : 'execution' }
IceSBLoadClassCommand >> methodsForSelectedClass [

	^ context methodsForSelectedClass
]

{ #category : 'execution' }
IceSBLoadClassCommand >> packageClasses [

	^ context packageClasses
]
