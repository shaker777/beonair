//
//  PasswordView_iPad.m
//  Speakermate
//
//  Created by Alexander Troitsky on 26.05.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import "PasswordView_iPad.h"

@implementation PasswordView_iPad
@synthesize password, delegate;


#pragma mark -
#pragma mark LOAD

- (void)viewDidLoad
{
    [super viewDidLoad];

    self.navigationItem.title = SMLocalizedString(@"Password", nil);
    
    UIBarButtonItem *closePasswordViewButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-close.png"] style:UIBarButtonItemStylePlain target:self action:@selector(closePasswordView)];
    self.navigationItem.rightBarButtonItem = closePasswordViewButtonItem;
    
    success = NO;
    
    protectedStreamLabel.text = SMLocalizedString(@"Protected stream", nil);
    warningLabel.text = SMLocalizedString(@"Wrong password", nil);
    passwordField.placeholder = SMLocalizedString(@"ENTER PASSWORD", nil);
    warningLabel.hidden = YES;
    [passwordField becomeFirstResponder];

}


#pragma mark -
#pragma mark METHODS

- (BOOL)textFieldShouldReturn:(UITextField *)theTextField {
    [self checkPassword];
    return YES;
}

-(void) checkPassword
{
    if ([passwordField.text isEqualToString:password]) {
        passwordField.text = nil;
        warningLabel.hidden = YES;
        success = YES;
        [self closePasswordView];
    }
    else {
        [passwordField becomeFirstResponder];
        passwordField.text = nil;
        warningLabel.hidden = NO;
    }
}

-(void) closePasswordView
{
    //AudioServicesPlaySystemSound(0x450);
    [self.delegate passwordViewController:self didPass:success];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
