//
//  CircularBuffer.h
//  Speakermate
//
//  Created by Alexander Troitsky on 06.03.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface CircularBuffer : NSObject

-(int) availableBytes;
-(id) initWithLength:(int)length;
-(void) produceToBuffer:(const void*)data ofLength:(int)length;
-(void) consumeBytesTo:(void *)buf OfLength:(int)length;
-(void) resetBuffer;

@end