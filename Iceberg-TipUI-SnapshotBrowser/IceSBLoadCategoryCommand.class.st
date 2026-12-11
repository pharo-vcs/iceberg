"
I am the snapshot browser command that loads the methods of the selected class category.
"
Class {
	#name : 'IceSBLoadCategoryCommand',
	#superclass : 'IceSnapshotBrowserCommand',
	#category : 'Iceberg-TipUI-SnapshotBrowser-Commands',
	#package : 'Iceberg-TipUI-SnapshotBrowser',
	#tag : 'Commands'
}

{ #category : 'defaults' }
IceSBLoadCategoryCommand class >> defaultName [

	^ 'Load category...'
]

{ #category : 'testing' }
IceSBLoadCategoryCommand >> canBeExecuted [ 

	^ self categorySelection isNotNil
]

{ #category : 'executing' }
IceSBLoadCategoryCommand >> categorySelection [

	^ context categorySelection
]

{ #category : 'executing' }
IceSBLoadCategoryCommand >> execute [
	"Load the entire selected category"

	| loader |

	loader := MCPackageLoader new.

	self methodsForSelectedClassCategory 
		do: [ :m | loader addDefinition: m ].
		
	loader load
]

{ #category : 'executing' }
IceSBLoadCategoryCommand >> methodsForSelectedClassCategory [

	^ context methodsForSelectedClassCategory 
]
