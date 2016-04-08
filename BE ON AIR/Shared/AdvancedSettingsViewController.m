//
//  AdvancedSettingsViewController.m
//  BE ON AIR
//
//  Created by Alexander Troitsky on 07.04.16.
//  Copyright © 2016 shaker@me.com. All rights reserved.
//

#import "AdvancedSettingsViewController.h"
#import "LocalizationSystem.h"

@interface AdvancedSettingsViewController () <UITextFieldDelegate>
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UITextField *textField;
@property (nonatomic, strong) NSNumberFormatter *numberFormatter;

@end

@implementation AdvancedSettingsViewController


- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    self.title = SMLocalizedString(@"Advanced settings", nil);
    
    self.numberFormatter = [[NSNumberFormatter alloc] init];
    self.numberFormatter.numberStyle = NSNumberFormatterDecimalStyle;
    
    float vshift = 0;
    float xpos = self.view.frame.size.width-65;
    if (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) {
        vshift = 44;
        xpos = 230;
    }
    
    
    self.titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(15, 20+vshift, 200, 40)];
    self.titleLabel.font = [UIFont fontWithName:@"Roboto-Regular" size:15];
    self.titleLabel.textColor = [UIColor darkTextColor];
    self.titleLabel.numberOfLines = 0;
    self.titleLabel.lineBreakMode = NSLineBreakByWordWrapping;
    self.titleLabel.text = SMLocalizedString(@"UDP Time-to-live (TTL)", nil);
    [self.view addSubview:self.titleLabel];
    
    self.textField = [[UITextField alloc] initWithFrame:CGRectMake(xpos, 25+vshift, 60, 30)];
    self.textField.delegate = self;
    self.textField.tintColor = [UIColor blueColor];
    self.textField.clearButtonMode = UITextFieldViewModeWhileEditing;
    self.textField.placeholder = @"0";
    self.textField.borderStyle = UITextBorderStyleRoundedRect;
    [self.view addSubview:self.textField];
    
    self.textField.text = @"0";
    if ([[NSUserDefaults standardUserDefaults] objectForKey:@"udp_ttl"]) {
        NSNumber *ttlNum = [[NSUserDefaults standardUserDefaults] objectForKey:@"udp_ttl"];
        self.textField.text = [NSString stringWithFormat:@"%@", ttlNum];
    }
    

}

#pragma mark -
#pragma mark TEXT FIELD

- (BOOL)textFieldShouldBeginEditing:(UITextField *)textField {
    return YES;
}

-(void) textFieldDidBeginEditing:(UITextField *)textField {
    
   
}

- (void)textFieldDidEndEditing:(UITextField *)textField {
    
    [self processTextInput:textField];
}


- (BOOL)textFieldShouldReturn:(UITextField *)currentTextField {
    
    [self processTextInput:currentTextField];
    
    [currentTextField resignFirstResponder];
    return YES;
}


-(void) processTextInput: (UITextField *) currentTextField
{
    if (currentTextField.text.length>0) {
        NSNumber *myNumber = [self.numberFormatter numberFromString:currentTextField.text];
        if (myNumber) {
            [[NSUserDefaults standardUserDefaults] setObject:myNumber forKey:@"udp_ttl"];
            [[NSUserDefaults standardUserDefaults] synchronize];
        }
        
    }
}



@end
