Class {
	#name : 'IceMemoryNoCommit',
	#superclass : 'IceNoCommit',
	#category : 'Iceberg-Memory-Core',
	#package : 'Iceberg-Memory',
	#tag : 'Core'
}

{ #category : 'API - properties' }
IceMemoryNoCommit >> properties [
	^ IceRepositoryProperties
		fromDictionary: Dictionary new
		commitish: self
]
