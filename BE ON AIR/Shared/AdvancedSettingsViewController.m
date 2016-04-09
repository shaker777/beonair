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
@property (nonatomic, strong) UITextView *infoTextView;

@property (nonatomic, strong) UIStepper *stepper;

@end

@implementation AdvancedSettingsViewController


- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    self.title = SMLocalizedString(@"Advanced settings", nil);
    
    self.numberFormatter = [[NSNumberFormatter alloc] init];
    self.numberFormatter.numberStyle = NSNumberFormatterDecimalStyle;
    
    float vshift = 0;
    float xpos = self.view.frame.size.width-114;
    float txtW = self.view.frame.size.width-40;
    if (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) {
        vshift = 44;
        xpos = 206;
        txtW = 280;
    }
    
    
    self.titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 25+vshift, 190, 30)];
    self.titleLabel.font = [UIFont fontWithName:@"Roboto-Medium" size:18];
    self.titleLabel.textColor = [UIColor darkTextColor];
    [self.view addSubview:self.titleLabel];
    
   
    self.stepper = [[UIStepper alloc]initWithFrame:CGRectMake(xpos, 25+vshift, 94, 30)];
    self.stepper.minimumValue = 1;
    self.stepper.tintColor = [UIColor blueColor];
    self.stepper.stepValue = 1;
    self.stepper.value = 1;
    if ([[NSUserDefaults standardUserDefaults] objectForKey:@"udp_ttl"]) {
        NSNumber *ttlNum = [[NSUserDefaults standardUserDefaults] objectForKey:@"udp_ttl"];
        self.stepper.value = [ttlNum doubleValue];}
    [self.stepper addTarget:self action:@selector(updateValue:) forControlEvents:UIControlEventValueChanged];
    
    [self.view addSubview:self.stepper];
    
    self.titleLabel.text = [NSString stringWithFormat:@"%@:  %i", @"UDP TTL", (int)self.stepper.value];
    
    self.infoTextView = [[UITextView alloc] initWithFrame:CGRectMake(15, self.titleLabel.frame.size.height+vshift+40, txtW, 300)];
    self.infoTextView.userInteractionEnabled = NO;
    self.infoTextView.font = [UIFont fontWithName:@"Roboto-Light" size:18];
    self.infoTextView.textColor = [UIColor grayColor];
    self.infoTextView.text = @"When working in WiFi infrastructure consisting of more than one router, like router->repeater or main switch with lot of access points it's recommended to try different setting from 1 to 2 or 3 to determine which settings allow maximum packets reach listener's device";
    [self.view addSubview:self.infoTextView];

}

- (void) updateValue:(UIStepper *) sender {
    
    self.titleLabel.text = [NSString stringWithFormat:@"%@:  %i", @"UDP TTL", (int)self.stepper.value];
    
    NSNumber *myNumber = [NSNumber numberWithDouble:sender.value];
    if (myNumber) {
        [[NSUserDefaults standardUserDefaults] setObject:myNumber forKey:@"udp_ttl"];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
    
    
    
    NSLog(@"updateValue : %f", self.stepper.value);

}


@end
