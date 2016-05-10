

#import <Foundation/Foundation.h>

@interface NSString (Crypt)

-(NSString*) encryptWithKey:(NSString*)key;
-(NSString*) decryptWithKey:(NSString*)key;

@end
