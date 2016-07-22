//
//  BeonairIAPHelper.m
//  Speakermate
//
//  Created by Alexander Troitsky on 08.08.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import "BeonairIAPHelper.h"

@implementation BeonairIAPHelper
+ (BeonairIAPHelper *)sharedInstance {
    static dispatch_once_t once;
    static BeonairIAPHelper * sharedInstance;
    dispatch_once(&once, ^{
#ifdef TESTER 
  
        
#else
        NSSet * productIdentifiers = [NSSet setWithObjects:
                                      @"com.speakermate.beonair.listenerpack",
                                      @"com.speakermate.beonair.speakerpack",
                                      @"com.speakermate.beonair.fullversion",
                                      nil];
        sharedInstance = [[self alloc] initWithProductIdentifiers:productIdentifiers];
#endif
    });
    return sharedInstance;
}
@end
