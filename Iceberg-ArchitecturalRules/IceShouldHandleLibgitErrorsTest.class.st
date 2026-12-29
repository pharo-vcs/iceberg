Class {
	#name : 'IceShouldHandleLibgitErrorsTest',
	#superclass : 'TestCase',
	#category : 'Iceberg-ArchitecturalRules-Tests',
	#package : 'Iceberg-ArchitecturalRules',
	#tag : 'Tests'
}

{ #category : 'rules' }
IceShouldHandleLibgitErrorsTest class >> libgitRepositoryHandleAccessors [
	self shouldBeImplemented.
]

{ #category : 'tests' }
IceShouldHandleLibgitErrorsTest >> check: aRuleClass on: aMethod [

	| rule critiques |
	rule := aRuleClass new.
	critiques := OrderedCollection new.
	aMethod ast withAllChildren do: [ :node | rule check: node forCritiquesDo: [ :critique | critiques add: critique ] ].
	^ critiques
]

{ #category : 'tests' }
IceShouldHandleLibgitErrorsTest >> testDefinedRepositoryAccessorDoesNotBreakRule [

	| critiques |
	critiques := self check: IceShouldHandleLibgitErrors on: IceLibgitRuleBreakerRepository >> #testDefinedRepositoryAccessor.

	self assertEmpty: critiques
]

{ #category : 'tests' }
IceShouldHandleLibgitErrorsTest >> testDirectHandleAccessWithErrorChecking [

	| critiques |
	critiques := self check: IceShouldHandleLibgitErrors on: IceLibgitRuleBreakerRepository >> #testMethodAccessHandleDirectlyWithErrorHandler.

	self assertEmpty: critiques
]

{ #category : 'tests' }
IceShouldHandleLibgitErrorsTest >> testDirectHandleAccessWithoutErrorChecking [

	| critiques |
	critiques := self check: IceShouldHandleLibgitErrors on: IceLibgitRuleBreakerRepository >> #testMethodAccessHandleDirectly.

	self denyEmpty: critiques
]

{ #category : 'tests' }
IceShouldHandleLibgitErrorsTest >> testHandleAccessThroughAllowedAccessorWithErrorChecking [

	| critiques |
	critiques := self check: IceShouldHandleLibgitErrors on: IceLibgitRuleBreakerRepository >> #testMethodAccessHandleThroughAccessorWithErrorHandler.

	self assertEmpty: critiques
]

{ #category : 'tests' }
IceShouldHandleLibgitErrorsTest >> testHandleAccessThroughAllowedAccessorWithoutErrorChecking [

	| critiques |
	critiques := self check: IceShouldHandleLibgitErrors on: IceLibgitRuleBreakerRepository >> #testMethodAccessHandleThroughAccessor.

	self denyEmpty: critiques
]

{ #category : 'tests' }
IceShouldHandleLibgitErrorsTest >> testHandleAccessThroughInheritedAccessorWithoutErrorChecking [

	| critiques |
	critiques := self check: IceShouldHandleLibgitErrors on: IceLibgitRuleBreakerRepository >> #testMethodAccessHandleThroughInheritedAccessor.

	self denyEmpty: critiques
]

{ #category : 'tests' }
IceShouldHandleLibgitErrorsTest >> testMethodNotBreakingRuleYieldsNoCritiques [

	| critiques |
	critiques := self check: IceShouldHandleLibgitErrors on: IceLibgitRuleBreakerRepository >> #testMethodNotBreakingRule.

	self assertEmpty: critiques
]

{ #category : 'tests' }
IceShouldHandleLibgitErrorsTest >> testMethodWithoutClassYieldsNoCritiques [

	| rule critiques |
	rule := IceShouldHandleLibgitErrors new.
	critiques := OrderedCollection new.
	(OCParser parseMethod: 'foo ^ self repositoryHandle bar') withAllChildren do: [ :node | rule check: node forCritiquesDo: [ :critique | critiques add: critique ] ].

	self assertEmpty: critiques
]

{ #category : 'tests' }
IceShouldHandleLibgitErrorsTest >> testNonDefinedRepositoryAccessorBreaksRule [

	| critiques |
	critiques := self check: IceShouldHandleLibgitErrors on: IceLibgitRuleBreakerRepository >> #testNonDefinedRepositoryAccessor.

	self denyEmpty: critiques
]

{ #category : 'tests' }
IceShouldHandleLibgitErrorsTest >> testOverriddenAccessorWithoutPragmaDoesNotBreakRule [

	| critiques |
	critiques := self check: IceShouldHandleLibgitErrors on: IceLibgitRuleBreakerOverridingRepository >> #testMethodSendsOverriddenAccessor.

	self assertEmpty: critiques
]
