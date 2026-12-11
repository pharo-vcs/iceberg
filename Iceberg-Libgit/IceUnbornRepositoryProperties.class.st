"
I am the properties of a repository that has no properties file yet. `asBornProperties` answers the properties to write.
"
Class {
	#name : 'IceUnbornRepositoryProperties',
	#superclass : 'IceRepositoryProperties',
	#category : 'Iceberg-Libgit-Core',
	#package : 'Iceberg-Libgit',
	#tag : 'Core'
}

{ #category : 'writing' }
IceUnbornRepositoryProperties >> addToChangeBuilder: anIceChangeImporter [ 

	"I'm unborn"
	^ self
]

{ #category : 'converting' }
IceUnbornRepositoryProperties >> asBornProperties [
	
	^ IceRepositoryProperties
		fromDictionary: properties
		commitish: commitish
]

{ #category : 'testing' }
IceUnbornRepositoryProperties >> isUnborn [

	^ true
]
