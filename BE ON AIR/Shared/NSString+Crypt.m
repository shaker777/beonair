//
//  NSString+Crypt.m
//  SPMCrypt
//
//  Created by dimich on 8/11/13.
//  Copyright (c) 2013 funnycodes.com. All rights reserved.
//

#import "NSString+Crypt.h"
//#import "NSData+Base64.h"
//#import "NSData+MKBase64.h"
#import "Base64.h"


@implementation NSString (Crypt)

-(NSString*) encryptWithKey:(NSString*)key
{
    NSData* data = [self dataUsingEncoding:NSUTF8StringEncoding];
    NSUInteger length = data.length;
    
    unsigned char* bytes = (unsigned char*)[data bytes];
    NSData* keyData = [key dataUsingEncoding:NSUTF8StringEncoding];
    NSUInteger keyLength = data.length - 1;
    unsigned char* keyBytes = (unsigned char*)[keyData bytes];
    char* resultBytes = (char*)malloc(length);
    memset(resultBytes, 0, length);
    
    NSMutableData* resultData = [NSMutableData data];
    for(NSUInteger i = 0; i < length; ++i)
        resultBytes[i] = bytes[i] ^ keyBytes[i & keyLength];
    
    [resultData appendBytes:resultBytes length:length];
    free(resultBytes);
    
    return [resultData base64EncodedString];
}

-(NSString*) decryptWithKey:(NSString*)key
{
    //NSData* data = [NSData dataFromBase64String:self];
    NSData* data = [NSData dataWithBase64EncodedString:self];
    NSUInteger length = data.length;
    unsigned char* bytes = (unsigned char*)[data bytes];
    NSData* keyData = [key dataUsingEncoding:NSUTF8StringEncoding];
    NSUInteger keyLength = data.length - 1;
    unsigned char* keyBytes = (unsigned char*)[keyData bytes];
    char* resultBytes = (char*)malloc(length + 1);
    memset(resultBytes, 0, length + 1); // fixed buf: null termination needed
    
    for(NSUInteger i = 0; i < length; ++i)
        resultBytes[i] = bytes[i] ^ keyBytes[i & keyLength];
    
    NSString* result = [NSString stringWithUTF8String:resultBytes];
    free(resultBytes);
    return result;
}

@end
