"
I represent a change to the `.properties` file Cypress keeps at the root of the code directory. `IceWorkingCopy>>#changesTo:` creates me.
"
Class {
	#name : 'IceCypressPropertiesChange',
	#superclass : 'IceChange',
	#category : 'Iceberg-Changes',
	#package : 'Iceberg',
	#tag : 'Changes'
}

{ #category : 'visiting' }
IceCypressPropertiesChange >> accept: anIceChangeImporter [ 
	
	anIceChangeImporter visitCypressPropertiesChange: self
]

{ #category : 'displaying' }
IceCypressPropertiesChange >> displayingProgressString [
	^ 'Comparing Cypress changes'
]
