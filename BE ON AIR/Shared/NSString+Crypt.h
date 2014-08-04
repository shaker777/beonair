//
//  NSString+Crypt.h
//  SPMCrypt
//
//  Created by dimich on 8/11/13.
//  Copyright (c) 2013 funnycodes.com. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface NSString (Crypt)

-(NSString*) encryptWithKey:(NSString*)key;
-(NSString*) decryptWithKey:(NSString*)key;

@end
