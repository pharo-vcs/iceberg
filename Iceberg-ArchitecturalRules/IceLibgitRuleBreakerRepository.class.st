"
I am a repository whose methods break or respect the rule `IceShouldHandleLibgitErrors` on purpose, so its tests check what the rule reports.
"
Class {
	#name : 'IceLibgitRuleBreakerRepository',
	#superclass : 'IceLibgitRepository',
	#category : 'Iceberg-ArchitecturalRules-Tests',
	#package : 'Iceberg-ArchitecturalRules',
	#tag : 'Tests'
}

{ #category : 'tests' }
IceLibgitRuleBreakerRepository >> testDefinedRepositoryAccessor [

	<repositoryHandleAccessor>
	^ handle
]

{ #category : 'tests' }
IceLibgitRuleBreakerRepository >> testMethodAccessHandleDirectly [

	^ handle allBranches
]

{ #category : 'tests' }
IceLibgitRuleBreakerRepository >> testMethodAccessHandleDirectlyWithErrorHandler [

	self handleLibgitError: [handle allBranches]
]

{ #category : 'tests' }
IceLibgitRuleBreakerRepository >> testMethodAccessHandleThroughAccessor [

	^ self testDefinedRepositoryAccessor allBranches
]

{ #category : 'tests' }
IceLibgitRuleBreakerRepository >> testMethodAccessHandleThroughAccessorWithErrorHandler [

	self handleLibgitError: [ self testDefinedRepositoryAccessor allBranches]
]

{ #category : 'tests' }
IceLibgitRuleBreakerRepository >> testMethodAccessHandleThroughInheritedAccessor [

	^ self repositoryHandle allBranches
]

{ #category : 'tests' }
IceLibgitRuleBreakerRepository >> testMethodNotBreakingRule [

	^ 1+1
]

{ #category : 'tests' }
IceLibgitRuleBreakerRepository >> testNonDefinedRepositoryAccessor [

	^ handle
]
