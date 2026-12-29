"
I override an accessor to the repository handle with a method that is not one, so the tests of the rule `IceShouldHandleLibgitErrors` check that sending it is not reported.
"
Class {
	#name : 'IceLibgitRuleBreakerOverridingRepository',
	#superclass : 'IceLibgitRuleBreakerRepository',
	#category : 'Iceberg-ArchitecturalRules-Tests',
	#package : 'Iceberg-ArchitecturalRules',
	#tag : 'Tests'
}

{ #category : 'tests' }
IceLibgitRuleBreakerOverridingRepository >> testDefinedRepositoryAccessor [

	^ nil
]

{ #category : 'tests' }
IceLibgitRuleBreakerOverridingRepository >> testMethodSendsOverriddenAccessor [

	^ self testDefinedRepositoryAccessor
]
