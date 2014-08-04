//
//  PasswordView_iPad.h
//  Speakermate
//
//  Created by Alexander Troitsky on 26.05.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <AudioToolbox/AudioToolbox.h>
#import "LocalizationSystem.h"

@protocol PasswordViewDelegate;
@interface PasswordView_iPad : UIViewController <UINavigationBarDelegate, UITextFieldDelegate>
{
    IBOutlet UITextField *passwordField;
    IBOutlet UILabel *protectedStreamLabel;
    IBOutlet UILabel *warningLabel;
    
    id <PasswordViewDelegate> __unsafe_unretained delegate;
    
    NSString *password;
    BOOL success;
}

@property (nonatomic, strong)               NSString *password;
@property(nonatomic, unsafe_unretained) id <PasswordViewDelegate> delegate;
@end



@protocol PasswordViewDelegate <NSObject>

- (void)passwordViewController:(PasswordView_iPad *)passwordViewController didPass:(BOOL) pass;

@end