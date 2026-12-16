"
I build the HTTPS URLs of remote repositories for `IceUrlBuilder`.
"
Class {
	#name : 'IceHttpsProtocol',
	#superclass : 'IceUrlProtocol',
	#category : 'Iceberg-Url',
	#package : 'Iceberg',
	#tag : 'Url'
}

{ #category : 'accessing' }
IceHttpsProtocol class >> description [
	
	^ 'HTTPS'
]

{ #category : 'accessing' }
IceHttpsProtocol >> bitbucketHost [

	^ 'bitbucket.org'
]

{ #category : 'composing' }
IceHttpsProtocol >> composeUrlWithHost: host repositoryPath: path [
	
	^ 'https://{1}/{2}.git' format: { host . path }
]
