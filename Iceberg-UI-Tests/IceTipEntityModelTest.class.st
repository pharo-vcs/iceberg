"
I check how `IceTipEntityModel` instances are created.

## Design Rationale

- A model wraps an entity, so `IceTipEntityModel class>>#new` refuses to answer an instance without one and its error tells the developer to use `IceTipEntityModel class>>#on:` instead.
"
Class {
	#name : 'IceTipEntityModelTest',
	#superclass : 'TestCase',
	#category : 'Iceberg-UI-Tests',
	#package : 'Iceberg-UI-Tests'
}

{ #category : 'tests - errors' }
IceTipEntityModelTest >> testNewRaisesErrorPointingToOn [

	self
		should: [ IceTipEntityModel new ]
		raise: Error
		withExceptionDo: [ :error | self assert: (error messageText includesSubstring: '#on:') ]
]
