"
I build the URL of a remote repository from its host, owner and project, with the HTTPS or SSH protocol.

## Variables

### Instance variables

- **host** (`String`): the host of the repository.
- **protocol** (`IceUrlProtocol`): the protocol of the URL, HTTPS by default.
- **path** (`String`): the owner and project, as `owner/project`.
"
Class {
	#name : 'IceUrlBuilder',
	#superclass : 'Object',
	#instVars : [
		'host',
		'protocol',
		'path'
	],
	#category : 'Iceberg-Core',
	#package : 'Iceberg',
	#tag : 'Core'
}

{ #category : 'accessing' }
IceUrlBuilder >> beBitbucket [
	"The host depends on the protocol, so the protocol has to be set before."

	self host: protocol bitbucketHost
]

{ #category : 'accessing' }
IceUrlBuilder >> beGitLab [

	self host: 'gitlab.com'
]

{ #category : 'accessing' }
IceUrlBuilder >> beGithub [
	
	self host: 'github.com'
]

{ #category : 'accessing' }
IceUrlBuilder >> beHttps [
	
	protocol := IceHttpsProtocol new
]

{ #category : 'accessing' }
IceUrlBuilder >> beSsh [
	
	protocol := IceSSHProtocol new
]

{ #category : 'building' }
IceUrlBuilder >> buildUrl [
	
	^ protocol
		composeUrlWithHost: host
		repositoryPath: path
]

{ #category : 'accessing' }
IceUrlBuilder >> host: aString [ 
	host := aString
]

{ #category : 'accessing' }
IceUrlBuilder >> path: aString [ 
	path := aString
]

{ #category : 'accessing' }
IceUrlBuilder >> protocol: aProtocol [ 
	protocol := aProtocol
]

{ #category : 'accessing' }
IceUrlBuilder >> username: aUsername project: aProject [ 
	
	path := aUsername, '/', aProject
]
