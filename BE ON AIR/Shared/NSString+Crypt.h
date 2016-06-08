

#import <Foundation/Foundation.h>
#import "Base64.h"

@interface NSString (Crypt)

-(NSString*) encryptWithKey:(NSString*)key;
-(NSString*) decryptWithKey:(NSString*)key;

@end
